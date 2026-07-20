import SwiftUI

@main
struct XiaoWaiStudioApp: App {
    @StateObject private var materialStore = MaterialStore()

    var body: some Scene {
        WindowGroup {
            AppRootView()
                .environmentObject(materialStore)
                .tint(AppPalette.coral)
        }
    }
}

enum AppPalette {
    static let coral = Color(red: 0.86, green: 0.22, blue: 0.17)
    static let teal = Color(red: 0.05, green: 0.46, blue: 0.42)
    static let gold = Color(red: 0.83, green: 0.57, blue: 0.08)
    static let ink = Color(red: 0.10, green: 0.11, blue: 0.13)
}

