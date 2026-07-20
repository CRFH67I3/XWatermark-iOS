import UIKit

enum WatermarkPosition: String, CaseIterable, Identifiable {
    case topLeft
    case topRight
    case center
    case bottomLeft
    case bottomRight

    var id: String { rawValue }

    var title: String {
        switch self {
        case .topLeft: return "左上"
        case .topRight: return "右上"
        case .center: return "居中"
        case .bottomLeft: return "左下"
        case .bottomRight: return "右下"
        }
    }

    fileprivate func origin(canvas: CGSize, box: CGSize, margin: CGFloat) -> CGPoint {
        switch self {
        case .topLeft:
            return CGPoint(x: margin, y: margin)
        case .topRight:
            return CGPoint(x: canvas.width - box.width - margin, y: margin)
        case .center:
            return CGPoint(x: (canvas.width - box.width) / 2, y: (canvas.height - box.height) / 2)
        case .bottomLeft:
            return CGPoint(x: margin, y: canvas.height - box.height - margin)
        case .bottomRight:
            return CGPoint(x: canvas.width - box.width - margin, y: canvas.height - box.height - margin)
        }
    }
}

enum ImageComposer {
    static func watermark(
        image: UIImage,
        text: String,
        position: WatermarkPosition,
        opacity: CGFloat,
        displayFontSize: CGFloat
    ) -> UIImage {
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = image.scale
        format.opaque = false

        let canvas = image.size
        let renderer = UIGraphicsImageRenderer(size: canvas, format: format)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: canvas))

            let cleanedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !cleanedText.isEmpty else { return }

            let referenceScale = max(1, canvas.width / 390)
            let fontSize = displayFontSize * referenceScale
            let margin = max(18 * referenceScale, canvas.width * 0.035)
            let horizontalPadding = 14 * referenceScale
            let verticalPadding = 9 * referenceScale
            let paragraph = NSMutableParagraphStyle()
            paragraph.alignment = .left
            paragraph.lineBreakMode = .byWordWrapping

            let attributes: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: fontSize, weight: .semibold),
                .foregroundColor: UIColor.white.withAlphaComponent(opacity),
                .paragraphStyle: paragraph
            ]

            let maximumWidth = max(80, canvas.width - (margin * 2) - (horizontalPadding * 2))
            let textBounds = (cleanedText as NSString).boundingRect(
                with: CGSize(width: maximumWidth, height: canvas.height),
                options: [.usesLineFragmentOrigin, .usesFontLeading],
                attributes: attributes,
                context: nil
            ).integral
            let boxSize = CGSize(
                width: textBounds.width + horizontalPadding * 2,
                height: textBounds.height + verticalPadding * 2
            )
            let boxOrigin = position.origin(canvas: canvas, box: boxSize, margin: margin)
            let boxRect = CGRect(origin: boxOrigin, size: boxSize)

            UIColor.black.withAlphaComponent(0.48 * opacity).setFill()
            UIBezierPath(
                roundedRect: boxRect,
                cornerRadius: 8 * referenceScale
            ).fill()

            let textRect = boxRect.insetBy(dx: horizontalPadding, dy: verticalPadding)
            (cleanedText as NSString).draw(
                with: textRect,
                options: [.usesLineFragmentOrigin, .usesFontLeading],
                attributes: attributes,
                context: nil
            )
        }
    }
}
