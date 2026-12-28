import Foundation
import UIKit

struct WatermarkSettings: Codable {
    var text: String
    var position: WatermarkPosition
    var opacity: Double
    var fontSize: Double
    var rotation: Double
    var characterSpacing: Double
    var blockSpacing: Double
    var lineSpacing: Double
    var colorRed: Double
    var colorGreen: Double
    var colorBlue: Double
}

enum WatermarkSessionStore {
    private static let directoryName = "WatermarkSession"

    private static var directoryURL: URL? {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?
            .appendingPathComponent(directoryName, isDirectory: true)
    }

    private static var settingsURL: URL? {
        directoryURL?.appendingPathComponent("settings.json")
    }

    private static var sourceImageURL: URL? {
        directoryURL?.appendingPathComponent("source.png")
    }

    private static var outputImageURL: URL? {
        directoryURL?.appendingPathComponent("watermarked.png")
    }

    static func saveSourceImage(_ image: UIImage) {
        guard let directoryURL = directoryURL,
              let sourceImageURL = sourceImageURL,
              let data = image.pngData()
        else { return }

        do {
            try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
            try data.write(to: sourceImageURL, options: [.atomic, .completeFileProtection])
        } catch {
            // A cache write failure must not block editing.
        }
    }

    static func save(settings: WatermarkSettings, outputImage: UIImage?) {
        guard let directoryURL = directoryURL, let settingsURL = settingsURL else { return }
        do {
            try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
            try JSONEncoder().encode(settings).write(to: settingsURL, options: [.atomic, .completeFileProtection])
            if let outputImageURL = outputImageURL, let data = outputImage?.pngData() {
                try data.write(to: outputImageURL, options: [.atomic, .completeFileProtection])
            }
        } catch {
            // A cache write failure must not block editing.
        }
    }

    static func loadSettings() -> WatermarkSettings? {
        guard let settingsURL = settingsURL,
              let data = try? Data(contentsOf: settingsURL)
        else { return nil }
        return try? JSONDecoder().decode(WatermarkSettings.self, from: data)
    }

    static func loadSourceImage() -> UIImage? {
        guard let sourceImageURL = sourceImageURL else { return nil }
        return UIImage(contentsOfFile: sourceImageURL.path)
    }

    static func loadOutputImage() -> UIImage? {
        guard let outputImageURL = outputImageURL else { return nil }
        return UIImage(contentsOfFile: outputImageURL.path)
    }

    static func clear() {
        guard let directoryURL = directoryURL else { return }
        try? FileManager.default.removeItem(at: directoryURL)
    }
}

extension Notification.Name {
    static let watermarkCacheCleared = Notification.Name("WatermarkSessionStore.cacheCleared")
}
