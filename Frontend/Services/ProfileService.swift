import Foundation

/// Reads and updates the current user's row in `public.profiles`.
/// RLS ensures we can only see/update our own row, so the queries can use
/// `id=eq.<auth.uid()>` without any extra server-side checks.
struct ProfileService {

    private let client = SupabaseClient.shared

    // MARK: - Fetch

    /// Load the profile for a specific user id (typically the signed-in user).
    func fetchProfile(userId: String) async throws -> UserProfile {
        // PostgREST returns an array even for single-row queries unless we
        // ask for a single object via the `Accept: application/vnd.pgrst.object+json`
        // header.
        let profile: UserProfile = try await client.send(
            .rest(path: "profiles"),
            method: .get,
            query: [
                URLQueryItem(name: "id",     value: "eq.\(userId)"),
                URLQueryItem(name: "select", value: "*")
            ],
            extraHeaders: ["Accept": "application/vnd.pgrst.object+json"],
            as: UserProfile.self
        )
        return profile
    }

    // MARK: - Update

    /// Apply edits made on the Profile screen.
    /// Returns the freshly written row so the UI can rebind to the truth.
    func updateProfile(_ profile: UserProfile) async throws -> UserProfile {
        // We tell PostgREST to return the updated row using the `Prefer` header.
        let response: [UserProfile] = try await client.send(
            .rest(path: "profiles"),
            method: .patch,
            query: [URLQueryItem(name: "id", value: "eq.\(profile.id)")],
            body: profile.updatePayload(),
            extraHeaders: ["Prefer": "return=representation"],
            as: [UserProfile].self
        )
        guard let updated = response.first else {
            throw SupabaseError.api(status: 200, message: "Update returned no rows")
        }
        return updated
    }
}
