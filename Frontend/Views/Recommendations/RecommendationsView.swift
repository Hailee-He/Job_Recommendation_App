import SwiftUI

/// "For You" tab. Calls the Postgres RPC `recommend_jobs` and shows ranked
/// results with explanations from matched skills and matched profile fields.
///
/// Navigation uses `NavigationLink(value:)` + `.navigationDestination(for:)`
/// instead of `onTapGesture`. This is what lets the heart Button inside
/// RecommendationCard actually receive its taps - the previous pattern
/// caused the parent gesture to swallow taps meant for the heart.
struct RecommendationsView: View {

    @EnvironmentObject var jobStore: JobStore
    @EnvironmentObject var appState: AppState

    @State private var isManualRefreshing = false

    private var profileSignature: String {
        guard let user = appState.currentUser else {
            return "no-user"
        }

        return [
            user.skills.joined(separator: ","),
            user.preferredCategories.joined(separator: ","),
            user.locationPreference,
            user.educationLevel,
            String(user.yearsExperience),
            user.major
        ].joined(separator: "|")
    }

    var body: some View {
        NavigationStack {
            Group {
                if jobStore.isLoadingRecommendations && jobStore.recommendations.isEmpty {
                    loadingState

                } else if jobStore.recommendations.isEmpty {
                    emptyState

                } else {
                    ScrollView {
                        VStack(spacing: 16) {
                            ForEach(jobStore.recommendations) { rec in
                                // Wrapping the card in NavigationLink(value:)
                                // makes the heart Button inside the card win
                                // taps that land on it, while taps anywhere
                                // else on the card push the detail view.
                                NavigationLink(value: rec.asJob) {
                                    RecommendationCard(rec: rec)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding()
                    }
                }
            }
            .refreshable {
                await reload()
            }
            .onAppear {
                Task {
                    await reload()
                }
            }
            .onChange(of: profileSignature) { _, _ in
                Task {
                    await reload()
                }
            }
            .navigationDestination(for: Job.self) { job in
                JobDetailView(job: job)
            }
            .navigationTitle("Recommended")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        Task {
                            await manualRefresh()
                        }
                    } label: {
                        Image(systemName: isManualRefreshing ? "arrow.clockwise.circle.fill" : "arrow.clockwise")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(.blue)
                            .frame(width: 36, height: 36)
                            .background(Color.blue.opacity(0.10))
                            .clipShape(Circle())
                    }
                    .disabled(isManualRefreshing || jobStore.isLoadingRecommendations)
                    .accessibilityLabel("Refresh recommendations")
                }
            }
        }
    }

    private var loadingState: some View {
        VStack(spacing: 12) {
            ProgressView()
            Text("Finding matches…")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: "sparkles")
                .font(.system(size: 42))
                .foregroundColor(.secondary)

            Text("No matches yet")
                .font(.headline)

            Text("Add skills, education, experience, major, and preferred categories on the Profile tab, then refresh.")
                .font(.caption)
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
                .padding(.horizontal, 40)

            Button {
                Task {
                    await manualRefresh()
                }
            } label: {
                Label("Refresh", systemImage: "arrow.clockwise")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.blue)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.blue.opacity(0.10))
                    .clipShape(Capsule())
            }
            .padding(.top, 6)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func manualRefresh() async {
        isManualRefreshing = true
        defer { isManualRefreshing = false }

        await reload()
    }

    private func reload() async {
        await jobStore.loadRecommendations()

        if let id = appState.currentUser?.id {
            await jobStore.loadFavorites(userId: id)
        }
    }
}

/// Card for a single recommendation row.
private struct RecommendationCard: View {

    @EnvironmentObject var jobStore: JobStore
    @EnvironmentObject var appState: AppState

    let rec: RecommendedJob

    private var isFavorite: Bool {
        jobStore.isFavorite(rec.asJob)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {

            // MARK: - Header
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 5) {
                    Text(rec.title)
                        .font(.headline)
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(rec.company)
                        .font(.subheadline)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()

                Button {
                    guard let userId = appState.currentUser?.id else { return }

                    Task {
                        await jobStore.toggleFavorite(for: rec.asJob, userId: userId)
                    }
                } label: {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.title3)
                        .foregroundColor(isFavorite ? .red : .gray)
                        // Match JobCard - 44x44 hit target so taps near
                        // the icon (not just on the glyph) reach the Button.
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }

            // MARK: - Match explanation
            VStack(alignment: .leading, spacing: 6) {
                Text(matchExplanation)
                    .font(.caption)
                    .foregroundColor(.green)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                if !rec.profileMatches.isEmpty {
                    Text("Profile match: \(rec.profileMatches.joined(separator: " · "))")
                        .font(.caption)
                        .foregroundColor(.blue)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            // MARK: - Chips
            HStack(spacing: 8) {
                Text("Score: \(rec.score)")
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.blue.opacity(0.10))
                    .foregroundColor(.blue)
                    .clipShape(Capsule())

                if rec.isRemote {
                    Text("Remote")
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Color.green.opacity(0.15))
                        .foregroundColor(.green)
                        .clipShape(Capsule())
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(.systemBackground))
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8)
    }

    private var matchExplanation: String {
        rec.matchedSkills.isEmpty
            ? "Matched on category / location"
            : "Matched skills: \(rec.matchedSkills.joined(separator: ", "))"
    }
}
