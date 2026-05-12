import SwiftUI

/// Top-level switcher. Picks Auth vs. Main based on AppState.isLoggedIn,
/// and resets the JobStore on logout so the next user starts fresh.
struct RootView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var jobStore: JobStore

    var body: some View {
        Group {
            if appState.isLoggedIn {
                MainTabView()
            } else {
                AuthView()
            }
        }
        .onChange(of: appState.isLoggedIn) { loggedIn in
            if !loggedIn { jobStore.reset() }
        }
    }
}
