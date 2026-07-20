import SwiftUI

struct AppRootView: View {
    var body: some View {
        TabView {
            DashboardView()
                .tabItem {
                    Label("工作台", systemImage: "square.grid.2x2")
                }

            MaterialLibraryView()
                .tabItem {
                    Label("素材", systemImage: "tray.full")
                }

            SettingsView()
                .tabItem {
                    Label("设置", systemImage: "gearshape")
                }
        }
    }
}

