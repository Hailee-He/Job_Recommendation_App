import Foundation

/// A single job posting. Mirrors the `public.jobs` row in Supabase.
///
/// Note: `favorite` is NOT a column on the jobs table - it lives in the
/// `favorites` join table. The UI gets that flag from `JobStore` instead.
struct Job: Codable, Identifiable, Hashable {

    let id: String                  // uuid
    let title: String
    let company: String
    let location: String
    let category: String
    let description: String?
    let requirements: [String]
    let skills: [String]
    let keyRequirements: [String]
    let isRemote: Bool
    let postedAt: Date?
    let jobUrl: String?

    enum CodingKeys: String, CodingKey {
        case id
        case title
        case company
        case location
        case category
        case description
        case requirements
        case skills
        case keyRequirements = "key_requirements"
        case isRemote = "is_remote"
        case postedAt = "posted_at"
        case jobUrl = "job_url"
    }

    init(
        id: String,
        title: String,
        company: String,
        location: String,
        category: String,
        description: String?,
        requirements: [String],
        skills: [String],
        keyRequirements: [String] = [],
        isRemote: Bool,
        postedAt: Date?,
        jobUrl: String? = nil
    ) {
        self.id = id
        self.title = title
        self.company = company
        self.location = location
        self.category = category
        self.description = description
        self.requirements = requirements
        self.skills = skills
        self.keyRequirements = keyRequirements
        self.isRemote = isRemote
        self.postedAt = postedAt
        self.jobUrl = jobUrl
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decode(String.self, forKey: .id)
        title = try container.decodeIfPresent(String.self, forKey: .title) ?? ""
        company = try container.decodeIfPresent(String.self, forKey: .company) ?? ""
        location = try container.decodeIfPresent(String.self, forKey: .location) ?? ""
        category = try container.decodeIfPresent(String.self, forKey: .category) ?? ""
        description = try container.decodeIfPresent(String.self, forKey: .description)
        requirements = try container.decodeIfPresent([String].self, forKey: .requirements) ?? []
        skills = try container.decodeIfPresent([String].self, forKey: .skills) ?? []
        keyRequirements = try container.decodeIfPresent([String].self, forKey: .keyRequirements) ?? []
        isRemote = try container.decodeIfPresent(Bool.self, forKey: .isRemote) ?? false
        postedAt = try container.decodeIfPresent(Date.self, forKey: .postedAt)
        jobUrl = try container.decodeIfPresent(String.self, forKey: .jobUrl)
    }
}

#if DEBUG
extension Job {
    /// A small in-memory list used only by SwiftUI previews so we don't have
    /// to stand up a real Supabase session just to see the layout.
    static let previewJobs: [Job] = [
        Job(
            id: "00000000-0000-0000-0000-000000000001",
            title: "iOS Engineer",
            company: "Northwind Mobile",
            location: "San Francisco, CA",
            category: "mobile",
            description: "Build customer-facing iOS features in SwiftUI.",
            requirements: ["3+ years iOS", "Swift / SwiftUI", "REST APIs"],
            skills: ["Swift", "SwiftUI", "REST"],
            keyRequirements: [
                "Education: Bachelor's degree or related technical degree preferred",
                "Experience: 3+ years of iOS development experience",
                "Focus: SwiftUI, REST APIs, and mobile app development"
            ],
            isRemote: false,
            postedAt: Date(),
            jobUrl: "https://www.usajobs.gov"
        ),
        Job(
            id: "00000000-0000-0000-0000-000000000002",
            title: "Backend Engineer",
            company: "Atlas Cloud",
            location: "Remote",
            category: "backend",
            description: "Own services end-to-end on our analytics platform.",
            requirements: ["Java or Go", "PostgreSQL"],
            skills: ["Java", "PostgreSQL", "AWS"],
            keyRequirements: [
                "Experience: Backend service development experience required",
                "Focus: Databases, APIs, and cloud infrastructure"
            ],
            isRemote: true,
            postedAt: Date(),
            jobUrl: "https://www.usajobs.gov"
        )
    ]
}
#endif
