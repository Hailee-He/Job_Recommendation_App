import Foundation

/// Thin URLSession-based client for the Supabase REST + Auth APIs.
///
/// We deliberately avoid the supabase-swift SDK so the project stays
/// dependency-free and the proposal's "Networking using URLSession" line
/// holds true. Every call returns either decoded data or throws a
/// `SupabaseError`.
final class SupabaseClient {

    static let shared = SupabaseClient()

    /// Access token for the currently signed-in user. Set by AuthService
    /// after sign-in / sign-up; cleared on sign-out.
    /// Reads/writes hop through `tokenQueue` so the UI thread never blocks
    /// on a network thread that's also touching the token.
    private var accessToken: String?
    private let tokenQueue = DispatchQueue(label: "supabase.token")

    private let session: URLSession

    private init() {
        let config = URLSessionConfiguration.default
        config.waitsForConnectivity = true
        config.timeoutIntervalForRequest = 30
        self.session = URLSession(configuration: config)
    }

    // MARK: - Token management

    func setAccessToken(_ token: String?) {
        tokenQueue.sync { self.accessToken = token }
    }

    func currentAccessToken() -> String? {
        tokenQueue.sync { self.accessToken }
    }

    // MARK: - Encoding / decoding helpers

    /// Shared decoder. Configures ISO-8601 with fractional seconds so we can
    /// parse Supabase timestamps like "2026-05-10T18:43:21.123456+00:00".
    static let jsonDecoder: JSONDecoder = {
        let decoder = JSONDecoder()
        let isoWithFraction = ISO8601DateFormatter()
        isoWithFraction.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let isoNoFraction = ISO8601DateFormatter()
        isoNoFraction.formatOptions = [.withInternetDateTime]

        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let raw = try container.decode(String.self)
            if let d = isoWithFraction.date(from: raw) { return d }
            if let d = isoNoFraction.date(from: raw)   { return d }
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "Unrecognized date format: \(raw)"
            )
        }
        return decoder
    }()

    static let jsonEncoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }()

    // MARK: - Request building

    enum HTTPMethod: String {
        case get    = "GET"
        case post   = "POST"
        case patch  = "PATCH"
        case delete = "DELETE"
    }

    /// Endpoint families. Auth has its own base URL and slightly different
    /// header rules, so we keep them split.
    enum Endpoint {
        case auth(path: String)
        case rest(path: String)

        func url() -> URL {
            switch self {
            case .auth(let p): return SupabaseConfig.authURL.appendingPathComponent(p)
            case .rest(let p): return SupabaseConfig.restURL.appendingPathComponent(p)
            }
        }
    }

    /// Build a request with the right Supabase headers attached.
    /// `query` items go onto the URL; `body` is JSON-encoded if provided.
    private func makeRequest(
        endpoint: Endpoint,
        method: HTTPMethod,
        query: [URLQueryItem] = [],
        body: Data? = nil,
        extraHeaders: [String: String] = [:]
    ) -> URLRequest {
        var components = URLComponents(url: endpoint.url(), resolvingAgainstBaseURL: false)!
        if !query.isEmpty {
            components.queryItems = query
        }

        var request = URLRequest(url: components.url!)
        request.httpMethod = method.rawValue
        request.setValue(SupabaseConfig.anonKey, forHTTPHeaderField: "apikey")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        // Bearer token: defaults to the user's JWT if signed in, otherwise
        // the anon key (Supabase still accepts that for endpoints that allow
        // anonymous access).
        let bearer = currentAccessToken() ?? SupabaseConfig.anonKey
        request.setValue("Bearer \(bearer)", forHTTPHeaderField: "Authorization")

        for (k, v) in extraHeaders {
            request.setValue(v, forHTTPHeaderField: k)
        }

        if let body {
            request.httpBody = body
        }
        return request
    }

    // MARK: - Public send / decode helpers

    /// Send and decode the JSON response into `T`.
    @discardableResult
    func send<T: Decodable>(
        _ endpoint: Endpoint,
        method: HTTPMethod,
        query: [URLQueryItem] = [],
        body: Encodable? = nil,
        extraHeaders: [String: String] = [:],
        as: T.Type
    ) async throws -> T {
        let data = try await sendRaw(
            endpoint, method: method, query: query,
            body: body, extraHeaders: extraHeaders
        )
        do {
            return try Self.jsonDecoder.decode(T.self, from: data)
        } catch {
            throw SupabaseError.decoding(error)
        }
    }

    /// Send and ignore the response body (e.g. DELETE).
    func sendVoid(
        _ endpoint: Endpoint,
        method: HTTPMethod,
        query: [URLQueryItem] = [],
        body: Encodable? = nil,
        extraHeaders: [String: String] = [:]
    ) async throws {
        _ = try await sendRaw(
            endpoint, method: method, query: query,
            body: body, extraHeaders: extraHeaders
        )
    }

    /// The actual HTTP round-trip. Throws on non-2xx status codes.
    /// Internal (not private) so AuthService can use it for the signup
    /// flow, where the response shape depends on the project's email
    /// confirmation setting.
    func sendRaw(
        _ endpoint: Endpoint,
        method: HTTPMethod,
        query: [URLQueryItem] = [],
        body: Encodable? = nil,
        extraHeaders: [String: String] = [:]
    ) async throws -> Data {

        let bodyData: Data?
        if let body {
            do {
                bodyData = try Self.jsonEncoder.encode(AnyEncodable(body))
            } catch {
                throw SupabaseError.encoding(error)
            }
        } else {
            bodyData = nil
        }

        let request = makeRequest(
            endpoint: endpoint,
            method: method,
            query: query,
            body: bodyData,
            extraHeaders: extraHeaders
        )

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw SupabaseError.transport(error)
        }

        guard let http = response as? HTTPURLResponse else {
            throw SupabaseError.invalidResponse
        }

        guard (200..<300).contains(http.statusCode) else {
            // Try to surface Supabase's structured error message.
            if let parsed = try? Self.jsonDecoder.decode(SupabaseErrorBody.self, from: data) {
                throw SupabaseError.api(status: http.statusCode, message: parsed.displayMessage)
            }
            let raw = String(data: data, encoding: .utf8) ?? ""
            throw SupabaseError.api(status: http.statusCode, message: raw.isEmpty ? "HTTP \(http.statusCode)" : raw)
        }

        return data
    }
}

// MARK: - Errors

enum SupabaseError: LocalizedError {
    case transport(Error)
    case invalidResponse
    case api(status: Int, message: String)
    case encoding(Error)
    case decoding(Error)
    case notAuthenticated

    var errorDescription: String? {
        switch self {
        case .transport(let e):           return "Network error: \(e.localizedDescription)"
        case .invalidResponse:            return "Invalid response from server"
        case .api(let status, let msg):   return "[\(status)] \(msg)"
        case .encoding(let e):            return "Encoding failed: \(e.localizedDescription)"
        case .decoding(let e):            return "Decoding failed: \(e.localizedDescription)"
        case .notAuthenticated:           return "You need to be signed in"
        }
    }
}

// MARK: - Internal helpers

/// Type-erased Encodable so `body: Encodable?` parameters work cleanly.
private struct AnyEncodable: Encodable {
    private let _encode: (Encoder) throws -> Void
    init(_ wrapped: Encodable) { self._encode = wrapped.encode }
    func encode(to encoder: Encoder) throws { try _encode(encoder) }
}
