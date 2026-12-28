import ImageIO
import UIKit

enum WatermarkPosition: String, CaseIterable, Identifiable, Codable {
    case topLeft
    case topRight
    case center
    case bottomLeft
    case bottomRight
    case fullScreen

    var id: String { rawValue }

    var title: String {
        switch self {
        case .topLeft: return NSLocalizedString("Top Left", comment: "")
        case .topRight: return NSLocalizedString("Top Right", comment: "")
        case .center: return NSLocalizedString("Center", comment: "")
        case .bottomLeft: return NSLocalizedString("Bottom Left", comment: "")
        case .bottomRight: return NSLocalizedString("Bottom Right", comment: "")
        case .fullScreen: return NSLocalizedString("Full Screen", comment: "")
        }
    }

    fileprivate var isFullScreen: Bool { self == .fullScreen }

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
        case .fullScreen:
            return .zero
        }
    }
}

enum ImageComposer {
    static let maxImportPixelSize: CGFloat = 4096

    static func downsampledImage(from data: Data, maxPixelSize: CGFloat = maxImportPixelSize) -> UIImage? {
        let sourceOptions = [kCGImageSourceShouldCache: false] as CFDictionary
        guard let source = CGImageSourceCreateWithData(data as CFData, sourceOptions) else {
            return nil
        }

        let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any]
        let pixelWidth = (properties?[kCGImagePropertyPixelWidth] as? NSNumber)?.doubleValue ?? 0
        let pixelHeight = (properties?[kCGImagePropertyPixelHeight] as? NSNumber)?.doubleValue ?? 0
        if max(pixelWidth, pixelHeight) <= Double(maxPixelSize) {
            return UIImage(data: data)
        }

        let thumbnailOptions: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
            kCGImageSourceThumbnailMaxPixelSize: maxPixelSize
        ]
        guard let cgImage = CGImageSourceCreateThumbnailAtIndex(
            source,
            0,
            thumbnailOptions as CFDictionary
        ) else {
            return nil
        }
        return UIImage(cgImage: cgImage)
    }

    static func rotatedClockwise(_ image: UIImage) -> UIImage {
        let size = image.size
        let rotatedSize = CGSize(width: size.height, height: size.width)
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = image.scale
        format.opaque = false
        let renderer = UIGraphicsImageRenderer(size: rotatedSize, format: format)
        return renderer.image { context in
            let cgContext = context.cgContext
            cgContext.translateBy(x: rotatedSize.width, y: 0)
            cgContext.rotate(by: .pi / 2)
            image.draw(in: CGRect(origin: .zero, size: size))
        }
    }

    static func watermark(
        image: UIImage,
        text: String,
        position: WatermarkPosition,
        opacity: CGFloat,
        displayFontSize: CGFloat,
        textColor: UIColor = .white,
        rotationDegrees: Double = 0,
        characterSpacing: Double = 0,
        blockSpacing: Double = 40,
        lineSpacing: Double = 20
    ) -> UIImage {
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = image.scale
        format.opaque = false

        let canvas = image.size
        let renderer = UIGraphicsImageRenderer(size: canvas, format: format)
        return renderer.image { rendererContext in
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
                .foregroundColor: textColor.withAlphaComponent(opacity),
                .paragraphStyle: paragraph,
                .kern: CGFloat(characterSpacing) * referenceScale
            ]

            let maximumWidth = max(80, canvas.width - (margin * 2) - (horizontalPadding * 2))
            let textBounds = (cleanedText as NSString).boundingRect(
                with: CGSize(width: maximumWidth, height: canvas.height),
                options: [.usesLineFragmentOrigin, .usesFontLeading],
                attributes: attributes,
                context: nil
            ).integral

            let angle = CGFloat(rotationDegrees) * .pi / 180

            if position.isFullScreen {
                drawFullScreenWatermark(
                    text: cleanedText,
                    attributes: attributes,
                    canvas: canvas,
                    textBounds: textBounds,
                    referenceScale: referenceScale,
                    angle: angle,
                    blockSpacing: blockSpacing,
                    lineSpacing: lineSpacing,
                    context: rendererContext.cgContext
                )
                return
            }

            let boxSize = CGSize(
                width: textBounds.width + horizontalPadding * 2,
                height: textBounds.height + verticalPadding * 2
            )
            let boxOrigin = position.origin(canvas: canvas, box: boxSize, margin: margin)
            let boxRect = CGRect(origin: boxOrigin, size: boxSize)
            let center = clampedCenter(
                CGPoint(x: boxRect.midX, y: boxRect.midY),
                rotatedSize: rotatedBoundingSize(of: boxSize, angle: angle),
                canvas: canvas,
                margin: margin
            )

            drawSingleWatermark(
                text: cleanedText,
                attributes: attributes,
                boxSize: boxSize,
                center: center,
                angle: angle,
                cornerRadius: 8 * referenceScale,
                horizontalPadding: horizontalPadding,
                verticalPadding: verticalPadding,
                opacity: opacity,
                context: rendererContext.cgContext
            )
        }
    }

    private static func drawSingleWatermark(
        text: String,
        attributes: [NSAttributedString.Key: Any],
        boxSize: CGSize,
        center: CGPoint,
        angle: CGFloat,
        cornerRadius: CGFloat,
        horizontalPadding: CGFloat,
        verticalPadding: CGFloat,
        opacity: CGFloat,
        context: CGContext
    ) {
        context.saveGState()
        context.translateBy(x: center.x, y: center.y)
        context.rotate(by: angle)

        let localRect = CGRect(
            x: -boxSize.width / 2,
            y: -boxSize.height / 2,
            width: boxSize.width,
            height: boxSize.height
        )
        UIColor.black.withAlphaComponent(0.48 * opacity).setFill()
        UIBezierPath(roundedRect: localRect, cornerRadius: cornerRadius).fill()

        let textRect = localRect.insetBy(dx: horizontalPadding, dy: verticalPadding)
        (text as NSString).draw(
            with: textRect,
            options: [.usesLineFragmentOrigin, .usesFontLeading],
            attributes: attributes,
            context: nil
        )
        context.restoreGState()
    }

    private static func drawFullScreenWatermark(
        text: String,
        attributes: [NSAttributedString.Key: Any],
        canvas: CGSize,
        textBounds: CGRect,
        referenceScale: CGFloat,
        angle: CGFloat,
        blockSpacing: Double,
        lineSpacing: Double,
        context: CGContext
    ) {
        let textSize = CGSize(
            width: max(1, textBounds.width),
            height: max(1, textBounds.height)
        )
        let horizontalGap = max(0, CGFloat(blockSpacing) * referenceScale)
        let verticalGap = max(0, CGFloat(lineSpacing) * referenceScale)
        let tileWidth = textSize.width + horizontalGap
        let tileHeight = textSize.height + verticalGap
        let diagonal = sqrt(canvas.width * canvas.width + canvas.height * canvas.height)
        let columns = Int((diagonal / tileWidth).rounded(.up)) + 2
        let rows = Int((diagonal / tileHeight).rounded(.up)) + 2

        context.saveGState()
        context.clip(to: CGRect(origin: .zero, size: canvas))
        context.translateBy(x: canvas.width / 2, y: canvas.height / 2)
        context.rotate(by: angle)

        for row in -rows...rows {
            let y = CGFloat(row) * tileHeight
            let rowOffset = row.isMultiple(of: 2) ? 0 : tileWidth / 2
            let isFlipped = !row.isMultiple(of: 2)
            for column in -columns...columns {
                let x = CGFloat(column) * tileWidth + rowOffset
                context.saveGState()
                context.translateBy(x: x, y: y)
                if isFlipped {
                    context.rotate(by: .pi)
                }
                let rect = CGRect(
                    x: -textSize.width / 2,
                    y: -textSize.height / 2,
                    width: textSize.width,
                    height: textSize.height
                )
                (text as NSString).draw(
                    with: rect,
                    options: [.usesLineFragmentOrigin, .usesFontLeading],
                    attributes: attributes,
                    context: nil
                )
                context.restoreGState()
            }
        }

        context.restoreGState()
    }

    private static func rotatedBoundingSize(of size: CGSize, angle: CGFloat) -> CGSize {
        let cosine = abs(cos(angle))
        let sine = abs(sin(angle))
        return CGSize(
            width: size.width * cosine + size.height * sine,
            height: size.width * sine + size.height * cosine
        )
    }

    private static func clampedCenter(
        _ center: CGPoint,
        rotatedSize: CGSize,
        canvas: CGSize,
        margin: CGFloat
    ) -> CGPoint {
        let halfWidth = rotatedSize.width / 2
        let halfHeight = rotatedSize.height / 2
        let minimumX = margin + halfWidth
        let maximumX = canvas.width - margin - halfWidth
        let minimumY = margin + halfHeight
        let maximumY = canvas.height - margin - halfHeight

        let x = minimumX <= maximumX ? min(max(center.x, minimumX), maximumX) : canvas.width / 2
        let y = minimumY <= maximumY ? min(max(center.y, minimumY), maximumY) : canvas.height / 2
        return CGPoint(x: x, y: y)
    }
}
