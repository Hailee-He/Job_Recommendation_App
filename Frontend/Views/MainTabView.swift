import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            JobsView()
                .tabItem {
                    Label("Jobs", systemImage: "list.bullet")
                }

            RecommendationsView()
                .tabItem {
                    Label("For You", systemImage: "sparkles")
                }

            FavoritesView()
                .tabItem {
                    Label("Favorites", systemImage: "heart")
                }

            ProfileView()
                .tabItem {
                    Label("Profile", systemImage: "person")
                }
        }
    }
}
