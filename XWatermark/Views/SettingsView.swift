import Foundation
import SwiftUI

struct SettingsView: View {
    @State private var alertMessage: String?

    private let openSourceURL = URL(string: "https://github.com/CRFH67I3/XWatermark-iOS")!

    var body: some View {
        Form {
            Section(NSLocalizedString("Storage", comment: "")) {
                Button {
                    clearLocalCache()
                } label: {
                    Label(NSLocalizedString("Clear Local Cache", comment: ""), systemImage: "trash")
                }
            }

            Section(NSLocalizedString("Application", comment: "")) {
                LabeledContent(NSLocalizedString("App Version", comment: ""), value: appVersion)
            }

            Section(NSLocalizedString("About", comment: "")) {
                VStack(alignment: .leading, spacing: 8) {
                    Text(AppInfo.displayName)
                        .font(.headline)
                    Text(NSLocalizedString("A local photo watermark tool.", comment: ""))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(NSLocalizedString("Open-source address", comment: ""))
                        .font(.subheadline.weight(.semibold))
                    Link(destination: openSourceURL) {
                        Text(openSourceURL.absoluteString)
                            .font(.footnote)
                    }
                }
                .padding(.vertical, 4)
            }
        }
        .navigationTitle(NSLocalizedString("Settings", comment: ""))
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .alert(NSLocalizedString("Notice", comment: ""), isPresented: alertBinding) {
            Button(NSLocalizedString("OK", comment: ""), role: .cancel) {}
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
        alertMessage = NSLocalizedString("Local cache cleared.", comment: "")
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
