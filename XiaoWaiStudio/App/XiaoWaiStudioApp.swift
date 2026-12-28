import SwiftUI

@main
struct XiaoWaiStudioApp: App {
    var body: some Scene {
        WindowGroup {
            AppRootView()
                .tint(AppPalette.coral)
        }
    }
}

enum AppPalette {
    static let coral = Color(red: 0.86, green: 0.22, blue: 0.17)
}
