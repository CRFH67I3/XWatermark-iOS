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

    func normalized() -> WatermarkSettings {
        var value = self
        value.opacity = min(max(opacity, 0), 1)
        value.fontSize = min(max(fontSize, 16), 56)
        value.rotation = min(max(rotation, 0), 180)
        value.characterSpacing = min(max(characterSpacing, 0), 20)
        value.blockSpacing = min(max(blockSpacing, 0), 200)
        value.lineSpacing = min(max(lineSpacing, 0), 200)
        value.colorRed = min(max(colorRed, 0), 1)
        value.colorGreen = min(max(colorGreen, 0), 1)
        value.colorBlue = min(max(colorBlue, 0), 1)
        return value
    }
}

enum WatermarkSessionStore {
    private static let directoryName = "WatermarkSession"
    private static let settingsName = "settings.json"
    private static let sourceImageName = "source.png"
    private static let outputImageName = "watermarked.png"

    private static var directoryURL: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent(directoryName, isDirectory: true)
    }

    private static var legacyDirectoryURL: URL? {
        FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first?
            .appendingPathComponent(directoryName, isDirectory: true)
    }

    private static var settingsURL: URL? {
        directoryURL?.appendingPathComponent(settingsName)
    }

    private static var sourceImageURL: URL? {
        directoryURL?.appendingPathComponent(sourceImageName)
    }

    private static var outputImageURL: URL? {
        directoryURL?.appendingPathComponent(outputImageName)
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
            try JSONEncoder().encode(settings.normalized()).write(
                to: settingsURL,
                options: [.atomic, .completeFileProtection]
            )
            if let outputImageURL = outputImageURL, let data = outputImage?.pngData() {
                try data.write(to: outputImageURL, options: [.atomic, .completeFileProtection])
            }
        } catch {
            // A cache write failure must not block editing.
        }
    }

    static func loadSettings() -> WatermarkSettings? {
        migrateLegacyCacheIfNeeded()
        guard let settingsURL = settingsURL,
              let sourceImageURL = sourceImageURL,
              let settingsDate = modificationDate(of: settingsURL),
              let sourceDate = modificationDate(of: sourceImageURL),
              sourceDate <= settingsDate,
              let data = try? Data(contentsOf: settingsURL),
              let decoded = try? JSONDecoder().decode(WatermarkSettings.self, from: data)
        else { return nil }
        return decoded.normalized()
    }

    static func loadSourceImage() -> UIImage? {
        guard let sourceImageURL = sourceImageURL else { return nil }
        return UIImage(contentsOfFile: sourceImageURL.path)
    }

    static func loadOutputImage() -> UIImage? {
        guard let outputImageURL = outputImageURL,
              let settingsURL = settingsURL,
              let outputDate = modificationDate(of: outputImageURL),
              let settingsDate = modificationDate(of: settingsURL),
              outputDate >= settingsDate
        else { return nil }
        return UIImage(contentsOfFile: outputImageURL.path)
    }

    static func clear() {
        guard let directoryURL = directoryURL else { return }
        try? FileManager.default.removeItem(at: directoryURL)
        if let legacyDirectoryURL = legacyDirectoryURL {
            try? FileManager.default.removeItem(at: legacyDirectoryURL)
        }
    }

    private static func modificationDate(of url: URL) -> Date? {
        try? url.resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate
    }

    private static func migrateLegacyCacheIfNeeded() {
        guard let directoryURL = directoryURL,
              let legacyDirectoryURL = legacyDirectoryURL,
              let settingsURL = settingsURL
        else { return }

        let fileManager = FileManager.default
        guard !fileManager.fileExists(atPath: settingsURL.path) else { return }

        let legacySettingsURL = legacyDirectoryURL.appendingPathComponent(settingsName)
        guard fileManager.fileExists(atPath: legacySettingsURL.path) else { return }

        do {
            try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
            for name in [settingsName, sourceImageName, outputImageName] {
                let source = legacyDirectoryURL.appendingPathComponent(name)
                let destination = directoryURL.appendingPathComponent(name)
                guard fileManager.fileExists(atPath: source.path),
                      !fileManager.fileExists(atPath: destination.path)
                else { continue }
                try fileManager.copyItem(at: source, to: destination)
            }
            try? fileManager.removeItem(at: legacyDirectoryURL)
        } catch {
            // Migration is best-effort; a new session can be created normally.
        }
    }
}

extension Notification.Name {
    static let watermarkCacheCleared = Notification.Name("WatermarkSessionStore.cacheCleared")
}
