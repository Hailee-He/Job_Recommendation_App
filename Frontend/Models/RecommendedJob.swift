import Foundation

/// Row returned by the `public.recommend_jobs(p_limit)` Postgres RPC.
struct RecommendedJob: Codable, Identifiable, Hashable {

    let id: String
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
    let score: Int
    let matchedSkills: [String]
    let profileMatches: [String]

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
        case score
        case matchedSkills = "matched_skills"
        case profileMatches = "profile_matches"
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
        score = try container.decodeIfPresent(Int.self, forKey: .score) ?? 0
        matchedSkills = try container.decodeIfPresent([String].self, forKey: .matchedSkills) ?? []
        profileMatches = try container.decodeIfPresent([String].self, forKey: .profileMatches) ?? []
    }

    /// Convert RecommendedJob to regular Job so JobDetailView can be reused.
    var asJob: Job {
        Job(
            id: id,
            title: title,
            company: company,
            location: location,
            category: category,
            description: description,
            requirements: requirements,
            skills: skills,
            keyRequirements: keyRequirements,
            isRemote: isRemote,
            postedAt: postedAt,
            jobUrl: jobUrl
        )
    }
}
