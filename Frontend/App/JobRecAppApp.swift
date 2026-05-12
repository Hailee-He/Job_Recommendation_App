import SwiftUI

@main
struct JobRecAppApp: App {
    @StateObject private var appState = AppState()
    @StateObject private var jobStore = JobStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(appState)
                .environmentObject(jobStore)
        }
    }
}
