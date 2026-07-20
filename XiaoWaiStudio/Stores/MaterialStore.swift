import Combine
import Foundation
import UIKit

final class MaterialStore: ObservableObject {
    @Published private(set) var items: [MaterialItem] = []

    private let fileManager: FileManager
    private let rootDirectory: URL
    private let indexURL: URL

    init(fileManager: FileManager = .default, rootDirectory: URL? = nil) {
        self.fileManager = fileManager

        let baseDirectory = rootDirectory
            ?? fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory
        self.rootDirectory = baseDirectory.appendingPathComponent("MaterialLibrary", isDirectory: true)
        self.indexURL = self.rootDirectory.appendingPathComponent("index.json")
        load()
    }

    func image(for item: MaterialItem) -> UIImage? {
        UIImage(contentsOfFile: fileURL(for: item).path)
    }

    @discardableResult
    func save(image: UIImage, title: String, kind: MaterialKind) throws -> MaterialItem {
        try ensureDirectory()

        let id = UUID()
        let filename = "\(id.uuidString).png"
        let fileURL = rootDirectory.appendingPathComponent(filename)
        guard let data = image.pngData() else {
            throw MaterialStoreError.imageEncodingFailed
        }

        try data.write(to: fileURL, options: .atomic)
        let cleanedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let item = MaterialItem(
            id: id,
            title: cleanedTitle.isEmpty ? kind.title : cleanedTitle,
            kind: kind,
            filename: filename
        )

        items.insert(item, at: 0)
        do {
            try persist()
        } catch {
            items.removeAll { $0.id == item.id }
            try? fileManager.removeItem(at: fileURL)
            throw error
        }
        return item
    }

    func delete(_ item: MaterialItem) throws {
        let previousItems = items
        items.removeAll { $0.id == item.id }

        do {
            try persist()
        } catch {
            items = previousItems
            throw error
        }

        let url = fileURL(for: item)
        if fileManager.fileExists(atPath: url.path) {
            try? fileManager.removeItem(at: url)
        }
    }

    func deleteAll() throws {
        if fileManager.fileExists(atPath: rootDirectory.path) {
            try fileManager.removeItem(at: rootDirectory)
        }
        items = []
    }

    private func fileURL(for item: MaterialItem) -> URL {
        rootDirectory.appendingPathComponent(item.filename)
    }

    private func ensureDirectory() throws {
        try fileManager.createDirectory(
            at: rootDirectory,
            withIntermediateDirectories: true,
            attributes: nil
        )
    }

    private func load() {
        guard let data = try? Data(contentsOf: indexURL) else { return }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        guard let decodedItems = try? decoder.decode([MaterialItem].self, from: data) else { return }
        items = decodedItems.filter { fileManager.fileExists(atPath: fileURL(for: $0).path) }
    }

    private func persist() throws {
        try ensureDirectory()
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(items)
        try data.write(to: indexURL, options: .atomic)
    }
}

enum MaterialStoreError: LocalizedError {
    case imageEncodingFailed

    var errorDescription: String? {
        switch self {
        case .imageEncodingFailed:
            return "图片编码失败。"
        }
    }
}
