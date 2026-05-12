import Foundation

/// Thin wrapper around Supabase GoTrue auth endpoints.
/// All methods throw `SupabaseError` on failure.
struct AuthService {

    private let client = SupabaseClient.shared

    // MARK: - Sign up

    /// Create a new user. Supabase will fire the `handle_new_user` trigger
    /// which inserts a row into `public.profiles` with the supplied full name.
    ///
    /// The response shape depends on the Supabase project setting
    /// **Authentication → Providers → Email → Confirm email**:
    ///   - OFF: returns a full session ({ access_token, refresh_token, user })
    ///          and we sign the user in immediately.
    ///   - ON:  returns just the user object (no token) because the email
    ///          link still needs to be clicked. We surface a clear error so
    ///          the UI can tell the user what to do instead of crashing.
    func signUp(email: String, password: String, fullName: String) async throws -> AuthResponse {
        let body = SignUpRequest(
            email: email,
            password: password,
            data: .init(full_name: fullName)
        )

        // Get raw bytes so we can probe both response shapes.
        let data = try await client.sendRaw(
            .auth(path: "signup"),
            method: .post,
            body: body
        )

        // Path A: full session - decode AuthResponse and sign in.
        if let response = try? SupabaseClient.jsonDecoder.decode(AuthResponse.self, from: data),
           !response.accessToken.isEmpty {
            client.setAccessToken(response.accessToken)
            return response
        }

        // Path B: email confirmation required - server returned just the
        // user object at the top level. Tell the caller in plain English.
        if (try? SupabaseClient.jsonDecoder.decode(AuthUser.self, from: data)) != nil {
            throw SupabaseError.api(
                status: 200,
                message: "Account created. Please check your email to confirm before signing in. " +
                         "(For the demo you can disable email confirmation in Supabase → " +
                         "Authentication → Providers → Email → \"Confirm email\".)"
            )
        }

        // Path C: something else entirely - surface the raw payload so we
        // at least have a clue when debugging.
        let raw = String(data: data, encoding: .utf8) ?? "<binary>"
        throw SupabaseError.api(status: 200, message: "Unexpected sign-up response: \(raw)")
    }

    // MARK: - Sign in

    func signIn(email: String, password: String) async throws -> AuthResponse {
        let body = SignInRequest(email: email, password: password)
        let response: AuthResponse = try await client.send(
            .auth(path: "token"),
            method: .post,
            query: [URLQueryItem(name: "grant_type", value: "password")],
            body: body,
            as: AuthResponse.self
        )
        client.setAccessToken(response.accessToken)
        return response
    }

    // MARK: - Sign out

    /// Invalidate the current session on the server and locally.
    /// We swallow the network error here - if the call fails we still want
    /// the local state cleared so the user lands back on the auth screen.
    func signOut() async {
        if client.currentAccessToken() != nil {
            try? await client.sendVoid(.auth(path: "logout"), method: .post)
        }
        client.setAccessToken(nil)
    }
}
