import UIKit
import XCTest
@testable import XWatermark

final class XWatermarkTests: XCTestCase {
    func testWatermarkPreservesCanvasSize() {
        let source = solidImage(size: CGSize(width: 640, height: 480))
        let output = ImageComposer.watermark(
            image: source,
            text: "Test Watermark",
            position: .bottomRight,
            opacity: 0.8,
            displayFontSize: 28
        )

        XCTAssertEqual(output.size, source.size)
    }

    func testFullScreenWatermarkPreservesCanvasSize() {
        let source = solidImage(size: CGSize(width: 640, height: 480))
        let output = ImageComposer.watermark(
            image: source,
            text: "FENN",
            position: .fullScreen,
            opacity: 0.8,
            displayFontSize: 28,
            textColor: .yellow,
            rotationDegrees: 30,
            characterSpacing: 2,
            blockSpacing: 32,
            lineSpacing: 16
        )

        XCTAssertEqual(output.size, source.size)
    }

    func testClockwiseRotationSwapsDimensions() {
        let source = solidImage(size: CGSize(width: 640, height: 480))
        let rotated = ImageComposer.rotatedClockwise(source)

        XCTAssertEqual(rotated.size.width, 480)
        XCTAssertEqual(rotated.size.height, 640)
    }

    private func solidImage(size: CGSize) -> UIImage {
        UIGraphicsImageRenderer(size: size).image { context in
            UIColor.systemRed.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }
}
