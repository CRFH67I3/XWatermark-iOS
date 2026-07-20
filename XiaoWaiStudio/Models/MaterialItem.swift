import Foundation

enum MaterialKind: String, Codable, CaseIterable, Identifiable {
    case watermarkedImage
    case qrCode
    case businessCard

    var id: String { rawValue }

    var title: String {
        switch self {
        case .watermarkedImage: return "水印图片"
        case .qrCode: return "二维码"
        case .businessCard: return "电子名片"
        }
    }

    var iconName: String {
        switch self {
        case .watermarkedImage: return "text.below.photo"
        case .qrCode: return "qrcode"
        case .businessCard: return "person.text.rectangle"
        }
    }
}

struct MaterialItem: Identifiable, Codable, Equatable {
    let id: UUID
    var title: String
    let kind: MaterialKind
    let filename: String
    let createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        kind: MaterialKind,
        filename: String,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.kind = kind
        self.filename = filename
        self.createdAt = createdAt
    }
}
