import SwiftUI

@main
struct XWatermarkApp: App {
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

enum AppInfo {
    // "X" followed by U+6C34 U+5370, written as escapes to keep source ASCII-only.
    static let displayName = "X\u{6C34}\u{5370}"
}
