import Foundation

// Deprecated. Kept only so existing references compile while we migrate.
// Use `SupabaseClient.shared` plus the per-domain service structs
// (`AuthService`, `ProfileService`, `JobsService`, `FavoritesService`).
@available(*, deprecated, message: "Use SupabaseClient + the per-domain services instead.")
final class APIService {
    static let shared = APIService()
    private init() {}
}
