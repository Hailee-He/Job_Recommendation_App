import SwiftUI

/// Card used by the Jobs and Recommendations lists.
///
/// IMPORTANT: This view contains a Button (the favorite heart). When the
/// card is wrapped in a NavigationLink, SwiftUI lets the inner Button
/// capture taps that land in its hit area. We explicitly give the heart
/// Button a 44x44 frame + contentShape(Rectangle) so the tap target meets
/// Apple's minimum and the inner button reliably wins over the outer link.
struct JobCard: View {

    @EnvironmentObject var jobStore: JobStore
    @EnvironmentObject var appState: AppState
    let job: Job

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {

            // MARK: - Top row: company + favorite heart
            HStack {
                Text(job.company)
                    .font(.caption)
                    .foregroundColor(.gray)
                    .lineLimit(2)

                Spacer()

                Button {
                    guard let userId = appState.currentUser?.id else { return }
                    Task {
                        await jobStore.toggleFavorite(for: job, userId: userId)
                    }
                } label: {
                    let isFav = jobStore.isFavorite(job)
                    Image(systemName: isFav ? "heart.fill" : "heart")
                        .foregroundColor(isFav ? .red : .gray)
                        .font(.system(size: 18, weight: .semibold))
                        // 44x44 hit area = Apple's recommended minimum.
                        // contentShape makes the whole frame tappable, not
                        // just the icon glyph, so the user doesn't need
                        // pixel-perfect aim.
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }

            // MARK: - Title
            Text(job.title)
                .font(.headline)
                .foregroundColor(.primary)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)

            // MARK: - Location + Remote pill
            HStack(spacing: 6) {
                Text(job.location)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                if job.isRemote {
                    Text("Remote")
                        .font(.caption2).bold()
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(Color.green.opacity(0.15))
                        .foregroundColor(.green)
                        .clipShape(Capsule())
                }
            }

            // MARK: - Skill tags (first 3)
            if !job.skills.isEmpty {
                HStack(spacing: 6) {
                    ForEach(job.skills.prefix(3), id: \.self) { skill in
                        Text(skill)
                            .font(.caption2)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(Color.blue.opacity(0.12))
                            .foregroundColor(.blue)
                            .cornerRadius(10)
                    }
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color(.systemBackground))
        )
        .shadow(color: .black.opacity(0.06), radius: 10, x: 0, y: 4)
    }
}
