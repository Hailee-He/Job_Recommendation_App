import Foundation

/// Reads from `public.jobs` and calls the `recommend_jobs` Postgres RPC.
struct JobsService {

    private let client = SupabaseClient.shared

    // MARK: - Browse

    /// Fetch every job, newest first.
    /// In a real app we would page (`Range` header / `limit` / `offset`).
    func fetchAllJobs() async throws -> [Job] {
        try await client.send(
            .rest(path: "jobs"),
            method: .get,
            query: [
                URLQueryItem(name: "select", value: "*"),
                URLQueryItem(name: "order",  value: "posted_at.desc")
            ],
            as: [Job].self
        )
    }

    /// Fetch a single job by id (used by JobDetailView when we only have an id).
    func fetchJob(id: String) async throws -> Job {
        try await client.send(
            .rest(path: "jobs"),
            method: .get,
            query: [
                URLQueryItem(name: "id",     value: "eq.\(id)"),
                URLQueryItem(name: "select", value: "*")
            ],
            extraHeaders: ["Accept": "application/vnd.pgrst.object+json"],
            as: Job.self
        )
    }

    // MARK: - Recommendations

    /// Call the Postgres RPC `recommend_jobs(p_limit)`.
    /// The function reads `auth.uid()` server-side so we don't pass user id.
    func fetchRecommendations(limit: Int = 10) async throws -> [RecommendedJob] {
        struct Body: Encodable { let p_limit: Int }
        return try await client.send(
            .rest(path: "rpc/recommend_jobs"),
            method: .post,
            body: Body(p_limit: limit),
            as: [RecommendedJob].self
        )
    }
}
