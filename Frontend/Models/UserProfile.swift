import Foundation

/// The user's profile row from `public.profiles`.
/// 1-to-1 with the auth user; created automatically by a Postgres trigger
/// when sign-up succeeds.
struct UserProfile: Codable, Identifiable, Equatable {

    let id: String
    var fullName: String
    var skills: [String]
    var preferredCategories: [String]
    var locationPreference: String

    // New profile fields for richer recommendation matching
    var educationLevel: String
    var yearsExperience: Int
    var major: String

    enum CodingKeys: String, CodingKey {
        case id
        case fullName            = "full_name"
        case skills
        case preferredCategories = "preferred_categories"
        case locationPreference  = "location_preference"
        case educationLevel      = "education_level"
        case yearsExperience     = "years_experience"
        case major
    }

    /// Payload used when the user edits their profile from the Profile screen.
    /// We send only the editable fields - id is set by the database.
    struct UpdatePayload: Encodable {
        var fullName: String
        var skills: [String]
        var preferredCategories: [String]
        var locationPreference: String
        var educationLevel: String
        var yearsExperience: Int
        var major: String

        enum CodingKeys: String, CodingKey {
            case fullName            = "full_name"
            case skills
            case preferredCategories = "preferred_categories"
            case locationPreference  = "location_preference"
            case educationLevel      = "education_level"
            case yearsExperience     = "years_experience"
            case major
        }
    }

    func updatePayload() -> UpdatePayload {
        UpdatePayload(
            fullName: fullName,
            skills: skills,
            preferredCategories: preferredCategories,
            locationPreference: locationPreference,
            educationLevel: educationLevel,
            yearsExperience: yearsExperience,
            major: major
        )
    }
}
