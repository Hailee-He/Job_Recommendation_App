import Foundation

struct LiveJobsService {

    private struct SearchRequest: Encodable {
        let keyword: String
        let location: String
        let skills: [String]
        let limit: Int
    }

    private struct SearchResponse: Decodable {
        let jobs: [Job]
    }

    func searchUSAJobs(
        keyword: String,
        location: String,
        skills: [String],
        limit: Int = 10
    ) async throws -> [Job] {

        let url = URL(string: "\(SupabaseConfig.url)/functions/v1/search-usajobs")!

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(SupabaseConfig.anonKey, forHTTPHeaderField: "apikey")

        let bearer = SupabaseClient.shared.currentAccessToken() ?? SupabaseConfig.anonKey
        request.setValue("Bearer \(bearer)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        let body = SearchRequest(
            keyword: keyword,
            location: location,
            skills: skills,
            limit: limit
        )

        request.httpBody = try SupabaseClient.jsonEncoder.encode(body)

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw SupabaseError.invalidResponse
        }

        guard (200..<300).contains(http.statusCode) else {
            let raw = String(data: data, encoding: .utf8) ?? "Unknown error"
            throw SupabaseError.api(status: http.statusCode, message: raw)
        }

        return try SupabaseClient.jsonDecoder.decode(SearchResponse.self, from: data).jobs
    }
}
