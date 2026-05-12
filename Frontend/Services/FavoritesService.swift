import Foundation

/// Reads / writes the `public.favorites` join table.
struct FavoritesService {

    private let client = SupabaseClient.shared

    // MARK: - Insert payload

    /// Body sent on POST. We always set `user_id` to the caller; RLS will
    /// reject the row if it doesn't match `auth.uid()`.
    private struct FavoritePayload: Encodable {
        let user_id: String
        let job_id: String
    }

    /// Lightweight row shape used by `listFavoriteJobIds`.
    private struct FavoriteRow: Decodable {
        let job_id: String
    }

    /// Joined response shape used by `listFavoriteJobs` - PostgREST embeds
    /// the related `jobs` row when we ask for `select=jobs(*)`.
    private struct FavoriteJoinRow: Decodable {
        let jobs: Job
    }

    // MARK: - List

    /// Just the job ids the user has favorited. Used to highlight hearts in
    /// the Jobs / Recommendations lists without fetching all the job data.
    func listFavoriteJobIds(userId: String) async throws -> Set<String> {
        let rows: [FavoriteRow] = try await client.send(
            .rest(path: "favorites"),
            method: .get,
            query: [
                URLQueryItem(name: "user_id", value: "eq.\(userId)"),
                URLQueryItem(name: "select",  value: "job_id")
            ],
            as: [FavoriteRow].self
        )
        return Set(rows.map(\.job_id))
    }

    /// Full joined list for the Favorites tab.
    func listFavoriteJobs(userId: String) async throws -> [Job] {
        let rows: [FavoriteJoinRow] = try await client.send(
            .rest(path: "favorites"),
            method: .get,
            query: [
                URLQueryItem(name: "user_id", value: "eq.\(userId)"),
                URLQueryItem(name: "select",  value: "jobs(*)")
            ],
            as: [FavoriteJoinRow].self
        )
        return rows.map(\.jobs)
    }

    // MARK: - Mutate

    func addFavorite(userId: String, jobId: String) async throws {
        try await client.sendVoid(
            .rest(path: "favorites"),
            method: .post,
            body: FavoritePayload(user_id: userId, job_id: jobId),
            extraHeaders: ["Prefer": "return=minimal"]
        )
    }

    func removeFavorite(userId: String, jobId: String) async throws {
        try await client.sendVoid(
            .rest(path: "favorites"),
            method: .delete,
            query: [
                URLQueryItem(name: "user_id", value: "eq.\(userId)"),
                URLQueryItem(name: "job_id",  value: "eq.\(jobId)")
            ]
        )
    }
}
