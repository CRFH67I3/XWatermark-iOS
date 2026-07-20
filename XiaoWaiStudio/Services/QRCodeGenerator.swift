import CoreImage
import CoreImage.CIFilterBuiltins
import UIKit

enum QRCodeGenerator {
    private static let context = CIContext()

    static func make(
        content: String,
        foreground: UIColor = .black,
        background: UIColor = .white,
        targetSize: CGFloat = 1024
    ) -> UIImage? {
        let cleanedContent = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cleanedContent.isEmpty else { return nil }

        let generator = CIFilter.qrCodeGenerator()
        generator.message = Data(cleanedContent.utf8)
        generator.correctionLevel = "M"
        guard let rawOutput = generator.outputImage else { return nil }

        let scale = max(1, floor(targetSize / rawOutput.extent.width))
        let scaledOutput = rawOutput.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
        let coloredOutput = scaledOutput.applyingFilter(
            "CIFalseColor",
            parameters: [
                "inputColor0": CIColor(color: foreground),
                "inputColor1": CIColor(color: background)
            ]
        )

        guard let cgImage = context.createCGImage(coloredOutput, from: coloredOutput.extent) else {
            return nil
        }
        return UIImage(cgImage: cgImage)
    }
}

