import Foundation

// ============================================================================
// Request / response shapes for Supabase GoTrue (the auth service).
// Endpoints used:
//   POST /auth/v1/signup
//   POST /auth/v1/token?grant_type=password
//   POST /auth/v1/logout
// ============================================================================

// MARK: - Sign up

/// Body sent to /auth/v1/signup.
/// We pass the user's full name through `data` so the Postgres signup trigger
/// can copy it into the profiles table.
struct SignUpRequest: Encodable {
    let email: String
    let password: String
    let data: SignUpMetadata

    struct SignUpMetadata: Encodable {
        let full_name: String
    }
}

// MARK: - Sign in

struct SignInRequest: Encodable {
    let email: String
    let password: String
}

// MARK: - Auth response (shared by sign-up and sign-in)

/// Successful auth response. `accessToken` is the JWT we attach to every
/// subsequent REST call as `Authorization: Bearer ...`.
struct AuthResponse: Decodable {
    let accessToken: String
    let refreshToken: String
    let expiresIn: Int
    let user: AuthUser

    enum CodingKeys: String, CodingKey {
        case accessToken  = "access_token"
        case refreshToken = "refresh_token"
        case expiresIn    = "expires_in"
        case user
    }
}

struct AuthUser: Decodable {
    let id: String
    let email: String?
}

// MARK: - Error envelope

/// GoTrue and PostgREST both return JSON error bodies. We try to decode this
/// shape first; if that fails we fall back to the raw HTTP status string.
struct SupabaseErrorBody: Decodable {
    let message: String?
    let error: String?
    let error_description: String?
    let msg: String?

    var displayMessage: String {
        message ?? error_description ?? error ?? msg ?? "Unknown error"
    }
}
