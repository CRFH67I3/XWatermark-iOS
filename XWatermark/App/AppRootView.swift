import SwiftUI

struct AppRootView: View {
    var body: some View {
        NavigationStack {
            WatermarkEditorView()
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        NavigationLink {
                            SettingsView()
                        } label: {
                            Image(systemName: "gearshape")
                        }
                        .accessibilityLabel("设置")
                    }
                }
        }
    }
}
