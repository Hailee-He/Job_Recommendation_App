import Foundation
import Combine

/// In-memory cache of the data shown on the Jobs / Recommendations / Favorites
/// tabs, plus the favorite-id set used by every JobCard's heart icon.
/// All mutations go through async methods that hit Supabase.
@MainActor
final class JobStore: ObservableObject {

    // MARK: - Published state

    @Published private(set) var jobs: [Job] = []
    @Published private(set) var recommendations: [RecommendedJob] = []
    @Published private(set) var favoriteJobs: [Job] = []
    @Published private(set) var favoriteIds: Set<String> = []

    @Published private(set) var isLoadingJobs: Bool = false
    @Published private(set) var isLoadingRecommendations: Bool = false
    @Published private(set) var isLoadingFavorites: Bool = false

    @Published var errorMessage: String?

    // MARK: - Dependencies

    private let jobsService = JobsService()
    private let favoritesService = FavoritesService()
    private let liveJobsService = LiveJobsService()

    // MARK: - Loaders

    /// Load the Jobs tab.
    ///
    /// Important:
    /// 1. First, try to call the USAJOBS Edge Function.
    ///    That function upserts live USAJOBS rows into public.jobs.
    /// 2. Then, always read the full public.jobs table.
    ///    This means the Jobs tab will show both:
    ///    - USAJOBS live rows
    ///    - REAL_SEED job links
    ///
    /// If USAJOBS fails, we still show REAL_SEED jobs from Supabase.
    func loadJobs() async {
        isLoadingJobs = true
        defer { isLoadingJobs = false }

        // Step 1: Best-effort refresh from USAJOBS.
        do {
            _ = try await liveJobsService.searchUSAJobs(
                keyword: "software engineer",
                location: "New York, NY",
                skills: [],
                limit: 10
            )
        } catch {
            print("USAJOBS refresh failed. Continuing with existing jobs:", describe(error))
        }

        // Step 2: Always load all jobs from Supabase.
        do {
            jobs = try await jobsService.fetchAllJobs()
            errorMessage = nil
        } catch {
            errorMessage = describe(error)
            print("Failed to load jobs:", describe(error))
        }
    }

    /// Search live USAJOBS and then reload the full jobs table.
    ///
    /// Use this from JobsView when the user searches or pulls to refresh.
    /// This still returns USAJOBS + REAL_SEED, because after the live refresh,
    /// we read all rows from public.jobs.
    func searchLiveJobs(
        keyword: String,
        location: String,
        skills: [String] = []
    ) async {
        isLoadingJobs = true
        defer { isLoadingJobs = false }

        // Step 1: Refresh USAJOBS into public.jobs.
        do {
            _ = try await liveJobsService.searchUSAJobs(
                keyword: keyword,
                location: location,
                skills: skills,
                limit: 10
            )
        } catch {
            print("USAJOBS refresh failed. Continuing with cached + REAL_SEED jobs:", describe(error))
        }

        // Step 2: Load USAJOBS + REAL_SEED together.
        do {
            jobs = try await jobsService.fetchAllJobs()
            errorMessage = nil
        } catch {
            errorMessage = describe(error)
            print("Failed to load jobs:", describe(error))
        }
    }

    func loadRecommendations() async {
        isLoadingRecommendations = true
        defer { isLoadingRecommendations = false }

        do {
            recommendations = try await jobsService.fetchRecommendations(limit: 20)
            errorMessage = nil
        } catch {
            errorMessage = describe(error)
            print("Failed to load recommendations:", describe(error))
        }
    }

    func loadFavorites(userId: String) async {
        isLoadingFavorites = true
        defer { isLoadingFavorites = false }

        do {
            async let ids = favoritesService.listFavoriteJobIds(userId: userId)
            async let jobs = favoritesService.listFavoriteJobs(userId: userId)

            self.favoriteIds = try await ids
            self.favoriteJobs = try await jobs
            errorMessage = nil
        } catch {
            errorMessage = describe(error)
            print("Failed to load favorites:", describe(error))
        }
    }

    // MARK: - Mutations

    func isFavorite(_ job: Job) -> Bool {
        favoriteIds.contains(job.id)
    }

    /// Optimistically flip the heart, then sync with Supabase.
    /// On failure we revert and surface an error.
    func toggleFavorite(for job: Job, userId: String) async {
        let wasFav = favoriteIds.contains(job.id)

        // Optimistic update
        if wasFav {
            favoriteIds.remove(job.id)
            favoriteJobs.removeAll { $0.id == job.id }
        } else {
            favoriteIds.insert(job.id)

            if !favoriteJobs.contains(where: { $0.id == job.id }) {
                favoriteJobs.insert(job, at: 0)
            }
        }

        do {
            if wasFav {
                try await favoritesService.removeFavorite(userId: userId, jobId: job.id)
            } else {
                try await favoritesService.addFavorite(userId: userId, jobId: job.id)
            }
        } catch {
            // Roll back optimistic update
            if wasFav {
                favoriteIds.insert(job.id)

                if !favoriteJobs.contains(where: { $0.id == job.id }) {
                    favoriteJobs.insert(job, at: 0)
                }
            } else {
                favoriteIds.remove(job.id)
                favoriteJobs.removeAll { $0.id == job.id }
            }

            errorMessage = describe(error)
            print("Failed to toggle favorite:", describe(error))
        }
    }

    // MARK: - Sign-out reset

    /// Called by RootView when the user logs out so the next user doesn't
    /// see the previous user's data flash into view.
    func reset() {
        jobs = []
        recommendations = []
        favoriteJobs = []
        favoriteIds = []

        isLoadingJobs = false
        isLoadingRecommendations = false
        isLoadingFavorites = false

        errorMessage = nil
    }

    // MARK: - Helpers

    private func describe(_ error: Error) -> String {
        (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
    }
}
