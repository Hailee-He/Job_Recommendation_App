import SwiftUI

/// Browse-all-jobs tab. Shows a unified list from `public.jobs`:
/// live USAJOBS rows refreshed through the `search-usajobs` Supabase Edge
/// Function plus REAL_SEED job links stored in Supabase. The live refresh
/// UPSERTs postings into `public.jobs`, then the app reloads the full table
/// so USAJOBS and seeded jobs appear together.
///
/// Navigation uses `NavigationLink(value:)` + `.navigationDestination(for:)`
/// instead of an `onTapGesture`. This is the SwiftUI-recommended pattern
/// when a card contains a Button: the inner Button (the heart) wins the
/// tap that lands on it, and the surrounding link handles the rest.
struct JobsView: View {

    @EnvironmentObject var jobStore: JobStore
    @EnvironmentObject var appState: AppState

    @State private var searchText = ""
    @State private var liveKeyword = "software engineer"
    @State private var liveLocation = "New York, NY"

    var filteredJobs: [Job] {
        guard !searchText.isEmpty else { return jobStore.jobs }

        return jobStore.jobs.filter {
            $0.title.localizedCaseInsensitiveContains(searchText) ||
            $0.company.localizedCaseInsensitiveContains(searchText) ||
            $0.location.localizedCaseInsensitiveContains(searchText)
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {

                    // Header
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Welcome back, \(appState.currentUser?.fullName ?? "")")
                            .font(.subheadline)
                            .foregroundColor(.gray)

                        Text("Find your next job")
                            .font(.largeTitle)
                            .bold()
                    }

                    // Banner
                    ZStack {
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )

                        VStack(alignment: .leading, spacing: 8) {
                            Text("Live & Curated Jobs")
                                .font(.headline)
                                .foregroundColor(.white)

                            Text("Pull down to refresh USAJOBS and view real job links")
                                .font(.caption)
                                .foregroundColor(.white.opacity(0.9))
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding()
                    }
                    .frame(height: 100)
                    .cornerRadius(16)

                    // Search bar
                    HStack {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gray)

                        TextField("Search jobs, companies, or locations", text: $searchText)
                            .textInputAutocapitalization(.never)
                            .autocorrectionDisabled()
                    }
                    .padding()
                    .background(Color(.systemBackground))
                    .cornerRadius(14)
                    .shadow(color: .black.opacity(0.04), radius: 6)

                    // Job list - loading / empty / data
                    if jobStore.isLoadingJobs && jobStore.jobs.isEmpty {
                        ProgressView("Loading jobs…")
                            .frame(maxWidth: .infinity, minHeight: 200)

                    } else if filteredJobs.isEmpty {
                        Text(searchText.isEmpty
                             ? "No jobs available yet."
                             : "No jobs match \"\(searchText)\".")
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity, minHeight: 100)

                    } else {
                        VStack(spacing: 16) {
                            ForEach(filteredJobs) { job in
                                // NavigationLink(value:) wraps the card so a
                                // tap anywhere on the card pushes JobDetailView -
                                // EXCEPT on the heart button inside JobCard,
                                // which SwiftUI lets win the tap.
                                NavigationLink(value: job) {
                                    JobCard(job: job)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }

                    if let err = jobStore.errorMessage {
                        Text(err)
                            .font(.footnote)
                            .foregroundColor(.red)
                    }
                }
                .padding()
            }
            .refreshable {
                await loadLiveJobs()
            }
            .task {
                if jobStore.jobs.isEmpty {
                    await loadLiveJobs()
                }
            }
            .onAppear {
                Task {
                    if let userId = appState.currentUser?.id {
                        await jobStore.loadFavorites(userId: userId)
                    }
                }
            }
            .navigationDestination(for: Job.self) { job in
                JobDetailView(job: job)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private func loadLiveJobs() async {
        await jobStore.searchLiveJobs(
            keyword: liveKeyword,
            location: liveLocation,
            skills: appState.currentUser?.skills ?? []
        )

        if let userId = appState.currentUser?.id {
            await jobStore.loadFavorites(userId: userId)
        }
    }
}
