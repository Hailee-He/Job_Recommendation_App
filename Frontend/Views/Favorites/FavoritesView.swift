import SwiftUI

/// Favorites tab. Pulls the user's favorited jobs from Supabase via JobStore.
/// Pull-to-refresh re-runs the join query.
struct FavoritesView: View {

    @EnvironmentObject var jobStore: JobStore
    @EnvironmentObject var appState: AppState

    var body: some View {
        NavigationStack {
            Group {
                if jobStore.isLoadingFavorites && jobStore.favoriteJobs.isEmpty {
                    ProgressView("Loading favorites…")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if jobStore.favoriteJobs.isEmpty {
                    VStack(spacing: 8) {
                        Image(systemName: "heart")
                            .font(.system(size: 40))
                            .foregroundColor(.secondary)
                        Text("No favorite jobs yet")
                            .foregroundColor(.secondary)
                        Text("Tap the heart on any job to save it here.")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    List {
                        ForEach(jobStore.favoriteJobs) { job in
                            NavigationLink(destination: JobDetailView(job: job)) {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(job.title).font(.headline)
                                    Text(job.company)
                                        .font(.subheadline).foregroundColor(.gray)
                                    Text(job.location)
                                        .font(.caption).foregroundColor(.secondary)
                                }
                            }
                            .swipeActions {
                                Button(role: .destructive) {
                                    Task { await unfavorite(job) }
                                } label: {
                                    Label("Unfavorite", systemImage: "heart.slash")
                                }
                            }
                        }
                    }
                }
            }
            .refreshable {
                await reloadFavorites()
            }
            .onAppear {
                Task { await reloadFavorites() }
            }
            .toolbar {
                Button {
                    Task { await reloadFavorites() }
                } label: {
                    Image(systemName: "arrow.clockwise")
                }
            }
            .navigationTitle("Favorites")
        }
    }

    private func reloadFavorites() async {
        guard let id = appState.currentUser?.id else { return }
        await jobStore.loadFavorites(userId: id)
    }

    private func unfavorite(_ job: Job) async {
        guard let id = appState.currentUser?.id else { return }
        await jobStore.toggleFavorite(for: job, userId: id)
    }
}
