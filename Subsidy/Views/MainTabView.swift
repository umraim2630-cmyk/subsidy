import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("ホーム", systemImage: "house.fill") }

            BrowseView()
                .tabItem { Label("さがす", systemImage: "square.grid.2x2.fill") }

            DocumentsView()
                .tabItem { Label("書類作成", systemImage: "doc.badge.plus") }

            SettingsView()
                .tabItem { Label("設定", systemImage: "gearshape.fill") }
        }
    }
}
