import SwiftUI
import UIKit

enum CardTheme: String, CaseIterable, Identifiable {
    case ink
    case coral
    case forest

    var id: String { rawValue }

    var title: String {
        switch self {
        case .ink: return "墨黑"
        case .coral: return "珊瑚"
        case .forest: return "松绿"
        }
    }

    var background: UIColor {
        switch self {
        case .ink: return UIColor(red: 0.09, green: 0.10, blue: 0.12, alpha: 1)
        case .coral: return UIColor(red: 0.95, green: 0.94, blue: 0.91, alpha: 1)
        case .forest: return UIColor(red: 0.08, green: 0.24, blue: 0.20, alpha: 1)
        }
    }

    var accent: UIColor {
        switch self {
        case .ink: return UIColor(red: 0.96, green: 0.33, blue: 0.25, alpha: 1)
        case .coral: return UIColor(red: 0.84, green: 0.20, blue: 0.16, alpha: 1)
        case .forest: return UIColor(red: 0.98, green: 0.75, blue: 0.24, alpha: 1)
        }
    }

    var primaryText: UIColor {
        switch self {
        case .coral: return UIColor(red: 0.10, green: 0.11, blue: 0.12, alpha: 1)
        case .ink, .forest: return .white
        }
    }

    var secondaryText: UIColor {
        primaryText.withAlphaComponent(0.68)
    }

    var swatch: Color { Color(uiColor: background) }
}

enum BusinessCardRenderer {
    static func render(draft: BusinessCardDraft, theme: CardTheme) -> UIImage {
        let size = CGSize(width: 1200, height: 675)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        format.opaque = true

        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            let bounds = CGRect(origin: .zero, size: size)
            theme.background.setFill()
            context.fill(bounds)

            theme.accent.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 26, height: size.height))
            context.fill(CGRect(x: 76, y: 83, width: 84, height: 10))

            draw(
                draft.name,
                at: CGPoint(x: 76, y: 125),
                font: .systemFont(ofSize: 72, weight: .bold),
                color: theme.primaryText,
                maxWidth: 720
            )
            draw(
                [draft.role, draft.company].filter { !$0.isEmpty }.joined(separator: "  ·  "),
                at: CGPoint(x: 80, y: 228),
                font: .systemFont(ofSize: 30, weight: .medium),
                color: theme.secondaryText,
                maxWidth: 720
            )

            let contacts = [
                ("电话", draft.phone),
                ("邮箱", draft.email),
                ("网站", draft.website)
            ].filter { !$0.1.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }

            for (index, contact) in contacts.enumerated() {
                let y = CGFloat(355 + index * 68)
                draw(
                    contact.0,
                    at: CGPoint(x: 80, y: y),
                    font: .systemFont(ofSize: 22, weight: .semibold),
                    color: theme.accent,
                    maxWidth: 90
                )
                draw(
                    contact.1,
                    at: CGPoint(x: 174, y: y - 2),
                    font: .systemFont(ofSize: 26, weight: .regular),
                    color: theme.primaryText,
                    maxWidth: 610
                )
            }

            let qrContent = draft.website.isEmpty ? draft.email : draft.website
            if let qrImage = QRCodeGenerator.make(content: qrContent, targetSize: 260) {
                let qrBackground = CGRect(x: 854, y: 214, width: 270, height: 270)
                UIColor.white.setFill()
                UIBezierPath(roundedRect: qrBackground, cornerRadius: 8).fill()
                let qrRect = CGRect(
                    x: qrBackground.midX - qrImage.size.width / 2,
                    y: qrBackground.midY - qrImage.size.height / 2,
                    width: qrImage.size.width,
                    height: qrImage.size.height
                )
                qrImage.draw(in: qrRect)
                draw(
                    "联系名片",
                    at: CGPoint(x: 854, y: 512),
                    font: .systemFont(ofSize: 23, weight: .medium),
                    color: theme.secondaryText,
                    maxWidth: 270,
                    alignment: .center
                )
            }
        }
    }

    private static func draw(
        _ text: String,
        at origin: CGPoint,
        font: UIFont,
        color: UIColor,
        maxWidth: CGFloat,
        alignment: NSTextAlignment = .left
    ) {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = alignment
        paragraph.lineBreakMode = .byTruncatingTail
        let attributes: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color,
            .paragraphStyle: paragraph
        ]
        (text as NSString).draw(
            in: CGRect(x: origin.x, y: origin.y, width: maxWidth, height: font.lineHeight + 8),
            withAttributes: attributes
        )
    }
}
