import Foundation
import Combine

/// Global session state.
/// Holds the access token and the signed-in user's profile, and exposes
/// async login / register / logout actions that the auth views call.
@MainActor
final class AppState: ObservableObject {

    // MARK: - Published state

    @Published private(set) var token: String?
    @Published private(set) var currentUser: UserProfile?
    @Published private(set) var isWorking: Bool = false
    @Published var errorMessage: String?

    var isLoggedIn: Bool { token != nil && currentUser != nil }

    // MARK: - Dependencies

    private let auth = AuthService()
    private let profileService = ProfileService()

    // Keys used to persist the access token across app launches.
    // For a real app prefer Keychain - UserDefaults is fine for a class demo.
    private let tokenKey  = "supabase.accessToken"
    private let userIdKey = "supabase.userId"

    init() {
        // Restore a previous session on launch (best effort - if the token
        // has expired, profile fetch will fail and we'll force re-login).
        if let saved = UserDefaults.standard.string(forKey: tokenKey) {
            self.token = saved
            SupabaseClient.shared.setAccessToken(saved)
            if let savedId = UserDefaults.standard.string(forKey: userIdKey) {
                Task { await loadProfile(userId: savedId, fallbackToLogout: true) }
            }
        }
    }

    // MARK: - Actions

    func register(email: String, password: String, fullName: String) async {
        await run {
            let response = try await self.auth.signUp(
                email: email, password: password, fullName: fullName
            )
            try await self.applySession(token: response.accessToken, userId: response.user.id)
        }
    }

    func login(email: String, password: String) async {
        await run {
            let response = try await self.auth.signIn(email: email, password: password)
            try await self.applySession(token: response.accessToken, userId: response.user.id)
        }
    }

    func logout() {
        Task {
            await auth.signOut()
            self.clearSession()
        }
    }

    /// Re-fetch the profile from Supabase (used after the user edits it).
    func refreshProfile() async {
        guard let userId = currentUser?.id else { return }
        await loadProfile(userId: userId, fallbackToLogout: false)
    }

    /// Push profile edits to Supabase and update local state.
    func saveProfile(_ profile: UserProfile) async {
        await run {
            let updated = try await self.profileService.updateProfile(profile)
            self.currentUser = updated
        }
    }

    // MARK: - Private helpers

    /// Persist a new session and load the matching profile row.
    /// Must be called on the main actor (it is - we're @MainActor).
    private func applySession(token: String, userId: String) async throws {
        self.token = token
        SupabaseClient.shared.setAccessToken(token)
        UserDefaults.standard.set(token,  forKey: tokenKey)
        UserDefaults.standard.set(userId, forKey: userIdKey)

        // Pull the profile row that the signup trigger created (or that
        // was already there for an existing user).
        let profile = try await profileService.fetchProfile(userId: userId)
        self.currentUser = profile
    }

    private func loadProfile(userId: String, fallbackToLogout: Bool) async {
        do {
            self.currentUser = try await profileService.fetchProfile(userId: userId)
        } catch {
            // If we can't load the profile (e.g. token expired) drop the
            // stale session so the user lands back on the auth screen.
            if fallbackToLogout {
                clearSession()
            } else {
                errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            }
        }
    }

    private func clearSession() {
        self.token = nil
        self.currentUser = nil
        SupabaseClient.shared.setAccessToken(nil)
        UserDefaults.standard.removeObject(forKey: tokenKey)
        UserDefaults.standard.removeObject(forKey: userIdKey)
    }

    /// Tiny helper that wraps any async work with the loading + error state
    /// so individual actions don't have to repeat the boilerplate.
    private func run(_ work: @escaping () async throws -> Void) async {
        isWorking = true
        errorMessage = nil
        defer { isWorking = false }
        do {
            try await work()
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }
}
