import Foundation

struct WatermarkPreset: Codable, Identifiable {
    let id: UUID
    var name: String
    var settings: WatermarkSettings
    var createdAt: Date

    init(
        id: UUID = UUID(),
        name: String,
        settings: WatermarkSettings,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.name = name
        self.settings = settings
        self.createdAt = createdAt
    }
}

enum WatermarkPresetStoreError: LocalizedError {
    case saveFailed
    case deleteFailed

    var errorDescription: String? {
        switch self {
        case .saveFailed:
            return NSLocalizedString("Unable to save the preset. Please try again.", comment: "")
        case .deleteFailed:
            return NSLocalizedString("Unable to delete the preset. Please try again.", comment: "")
        }
    }
}

enum WatermarkPresetStore {
    private static let directoryName = "WatermarkPresets"
    private static let fileName = "presets.json"

    private static var directoryURL: URL? {
        FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first?
            .appendingPathComponent(directoryName, isDirectory: true)
    }

    private static var fileURL: URL? {
        directoryURL?.appendingPathComponent(fileName)
    }

    static func load() -> [WatermarkPreset] {
        guard let fileURL = fileURL,
              let data = try? Data(contentsOf: fileURL)
        else { return [] }
        return (try? JSONDecoder().decode([WatermarkPreset].self, from: data)) ?? []
    }

    @discardableResult
    static func add(name: String, settings: WatermarkSettings) throws -> WatermarkPreset {
        var presets = load()
        let preset = WatermarkPreset(name: name, settings: settings)
        presets.insert(preset, at: 0)
        do {
            try persist(presets)
            return preset
        } catch {
            throw WatermarkPresetStoreError.saveFailed
        }
    }

    static func delete(id: UUID) throws {
        var presets = load()
        presets.removeAll { $0.id == id }
        do {
            try persist(presets)
        } catch {
            throw WatermarkPresetStoreError.deleteFailed
        }
    }

    private static func persist(_ presets: [WatermarkPreset]) throws {
        guard let directoryURL = directoryURL, let fileURL = fileURL else {
            throw WatermarkPresetStoreError.saveFailed
        }
        try FileManager.default.createDirectory(at: directoryURL, withIntermediateDirectories: true)
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(presets).write(to: fileURL, options: [.atomic, .completeFileProtection])
    }
}
