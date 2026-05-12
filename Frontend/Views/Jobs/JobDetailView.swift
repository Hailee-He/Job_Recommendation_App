import SwiftUI

struct JobDetailView: View {
    let job: Job

    @EnvironmentObject var jobStore: JobStore
    @EnvironmentObject var appState: AppState
    @Environment(\.dismiss) private var dismiss

    private var displayKeyRequirements: [String] {
        if !job.keyRequirements.isEmpty {
            return Array(job.keyRequirements.prefix(6))
        }

        return extractKeyRequirementsFromJob()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {

                // MARK: - Header
                VStack(alignment: .leading, spacing: 10) {
                    HStack(alignment: .top) {
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.title2)
                                .foregroundColor(.primary)
                                .padding(12)
                                .background(.ultraThinMaterial)
                                .clipShape(Circle())
                        }

                        Spacer()

                        Button {
                            Task {
                                if let userId = appState.currentUser?.id {
                                    await jobStore.toggleFavorite(for: job, userId: userId)
                                }
                            }
                        } label: {
                            Image(systemName: jobStore.isFavorite(job) ? "heart.fill" : "heart")
                                .font(.title2)
                                .foregroundColor(jobStore.isFavorite(job) ? .red : .gray)
                                .padding(12)
                                .background(.ultraThinMaterial)
                                .clipShape(Circle())
                        }
                    }

                    Text(job.title)
                        .font(.largeTitle)
                        .bold()
                        .fixedSize(horizontal: false, vertical: true)

                    Text(job.company)
                        .font(.title3)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: 10) {
                        Text(job.location)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .fixedSize(horizontal: false, vertical: true)

                        if job.isRemote {
                            Text("Remote")
                                .font(.caption)
                                .bold()
                                .foregroundColor(.green)
                                .padding(.horizontal, 10)
                                .padding(.vertical, 5)
                                .background(Color.green.opacity(0.12))
                                .clipShape(Capsule())
                        }
                    }
                }

                Divider()

                // MARK: - Description
                VStack(alignment: .leading, spacing: 12) {
                    Text("Description")
                        .font(.headline)

                    Text(shortDescription)
                        .font(.body)
                        .foregroundColor(.primary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                // MARK: - Key Requirements
                if !displayKeyRequirements.isEmpty {
                    Divider()

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Key Requirements")
                            .font(.headline)

                        ForEach(displayKeyRequirements, id: \.self) { item in
                            HStack(alignment: .top, spacing: 8) {
                                Text("•")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)

                                Text(item)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                }

                // MARK: - Job Link
                if let urlString = job.jobUrl,
                   !urlString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
                   let url = URL(string: urlString) {
                    Divider()

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Job Link")
                            .font(.headline)

                        Link(destination: url) {
                            HStack(spacing: 10) {
                                Image(systemName: "link")

                                Text("Open original job posting")
                                    .fontWeight(.semibold)

                                Spacer()

                                Image(systemName: "arrow.up.right")
                            }
                            .font(.subheadline)
                            .foregroundColor(.blue)
                            .padding()
                            .background(Color.blue.opacity(0.10))
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                }

                // MARK: - Skills
                if !job.skills.isEmpty {
                    Divider()

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Skills")
                            .font(.headline)

                        LazyVGrid(
                            columns: [GridItem(.adaptive(minimum: 95), spacing: 8)],
                            alignment: .leading,
                            spacing: 8
                        ) {
                            ForEach(job.skills, id: \.self) { skill in
                                Text(skill)
                                    .font(.caption)
                                    .foregroundColor(.blue)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(Color.blue.opacity(0.12))
                                    .clipShape(Capsule())
                            }
                        }
                    }
                }

                // MARK: - Full Requirements
                if !job.requirements.isEmpty {
                    Divider()

                    DisclosureGroup {
                        VStack(alignment: .leading, spacing: 14) {
                            ForEach(job.requirements, id: \.self) { req in
                                Text(req)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                        .padding(.top, 10)
                    } label: {
                        Text("Full Requirements")
                            .font(.headline)
                            .foregroundColor(.primary)
                    }
                }
            }
            .padding()
            .padding(.bottom, 100)
        }
        .navigationBarBackButtonHidden(true)
        .toolbar(.hidden, for: .navigationBar)
    }

    private var shortDescription: String {
        let text = (job.description ?? "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        if text.isEmpty {
            return "No description provided."
        }

        if text.count <= 450 {
            return text
        }

        let index = text.index(text.startIndex, offsetBy: 450)
        return String(text[..<index]) + "..."
    }

    private func extractKeyRequirementsFromJob() -> [String] {
        let fullText = (
            (job.description ?? "") + " " + job.requirements.joined(separator: " ")
        ).lowercased()

        var results: [String] = []

        if fullText.contains("bachelor") ||
            fullText.contains("degree") ||
            fullText.contains("4-year course") {
            results.append("Education: Bachelor's degree or equivalent education may be required")
        }

        if fullText.contains("master") ||
            fullText.contains("graduate") {
            results.append("Education: Graduate-level education may qualify for higher levels")
        }

        if fullText.contains("ph.d") ||
            fullText.contains("phd") ||
            fullText.contains("doctoral") {
            results.append("Education: PhD or doctoral-level education may qualify for advanced levels")
        }

        if fullText.contains("1 year") ||
            fullText.contains("one year") ||
            fullText.contains("specialized work experience") ||
            fullText.contains("specialized experience") {
            results.append("Experience: At least 1 year of specialized experience may be required")
        }

        if fullText.contains("3 years") ||
            fullText.contains("3 full years") ||
            fullText.contains("three years") {
            results.append("Experience: 3 years of related experience may be required for some levels")
        }

        var majors: [String] = []

        if fullText.contains("computer science") {
            majors.append("Computer Science")
        }

        if fullText.contains("engineering") ||
            fullText.contains("engineer") {
            majors.append("Engineering")
        }

        if fullText.contains("mathematics") ||
            fullText.contains("math") {
            majors.append("Mathematics")
        }

        if fullText.contains("electronics") ||
            fullText.contains("electronic") {
            majors.append("Electronics")
        }

        if !majors.isEmpty {
            results.append("Major: \(Array(Set(majors)).sorted().joined(separator: ", ")) or related field")
        }

        var focus: [String] = []

        if fullText.contains("software") ||
            fullText.contains("programmer") {
            focus.append("software development")
        }

        if fullText.contains("data") ||
            fullText.contains("analysis") {
            focus.append("data analysis")
        }

        if fullText.contains("navigation") ||
            fullText.contains("navigational") {
            focus.append("navigation systems")
        }

        if fullText.contains("communication") ||
            fullText.contains("telecommunications") {
            focus.append("communications systems")
        }

        if fullText.contains("radar") {
            focus.append("radar systems")
        }

        if fullText.contains("testing") ||
            fullText.contains("test equipment") {
            focus.append("testing / troubleshooting")
        }

        if !focus.isEmpty {
            results.append("Focus: \(Array(Set(focus)).sorted().prefix(4).joined(separator: ", "))")
        }

        if fullText.contains("transcript") {
            results.append("Documents: College transcript may be required")
        }

        return Array(results.prefix(6))
    }
}
