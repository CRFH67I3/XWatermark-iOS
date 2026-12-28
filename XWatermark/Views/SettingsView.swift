import Foundation
import SwiftUI

struct SettingsView: View {
    @State private var alertMessage: String?

    private let openSourceURL = URL(string: "https://github.com/CRFH67I3/XWatermark-iOS")!

    var body: some View {
        Form {
            Section("Storage") {
                Button {
                    clearLocalCache()
                } label: {
                    Label("Clear Local Cache", systemImage: "trash")
                }
            }

            Section("Application") {
                LabeledContent("App Version", value: appVersion)
            }

            Section("About") {
                VStack(alignment: .leading, spacing: 8) {
                    Text(AppInfo.displayName)
                        .font(.headline)
                    Text("A local photo watermark tool.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("Open-source address")
                        .font(.subheadline.weight(.semibold))
                    Link(destination: openSourceURL) {
                        Text(openSourceURL.absoluteString)
                            .font(.footnote)
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .alert("Notice", isPresented: alertBinding) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(alertMessage ?? "")
        }
    }

    private var alertBinding: Binding<Bool> {
        Binding(
            get: { alertMessage != nil },
            set: { if !$0 { alertMessage = nil } }
        )
    }

    private var appVersion: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String
        return [version, build.map { "(\($0))" }].compactMap { $0 }.joined(separator: " ")
    }

    private func clearLocalCache() {
        LocalCacheCleaner.clear()
        WatermarkSessionStore.clear()
        NotificationCenter.default.post(name: .watermarkCacheCleared, object: nil)
        alertMessage = "Local cache cleared."
    }
}

enum LocalCacheCleaner {
    static func clear() {
        URLCache.shared.removeAllCachedResponses()

        let fileManager = FileManager.default
        clearDirectory(fileManager.urls(for: .cachesDirectory, in: .userDomainMask).first, fileManager: fileManager)
        clearDirectory(fileManager.temporaryDirectory, fileManager: fileManager)

        if let applicationSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first {
            let legacyMaterialDirectory = applicationSupport.appendingPathComponent("MaterialLibrary", isDirectory: true)
            if fileManager.fileExists(atPath: legacyMaterialDirectory.path) {
                try? fileManager.removeItem(at: legacyMaterialDirectory)
            }
        }
    }

    private static func clearDirectory(_ directory: URL?, fileManager: FileManager) {
        guard let directory,
              let contents = try? fileManager.contentsOfDirectory(at: directory, includingPropertiesForKeys: nil)
        else { return }
        for item in contents {
            try? fileManager.removeItem(at: item)
        }
    }
}
