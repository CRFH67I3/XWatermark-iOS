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

    func testClockwiseRotationMovesLeftEdgeToTop() throws {
        let source = twoToneImage()
        let rotated = ImageComposer.rotatedClockwise(source)

        let left = try XCTUnwrap(rgba(source, x: 1, y: 1))
        let right = try XCTUnwrap(rgba(source, x: 9, y: 1))
        let top = try XCTUnwrap(rgba(rotated, x: 1, y: 1))
        let bottom = try XCTUnwrap(rgba(rotated, x: 1, y: 7))
        XCTAssertLessThanOrEqual(abs(top.red - left.red), 2)
        XCTAssertLessThanOrEqual(abs(top.green - left.green), 2)
        XCTAssertLessThanOrEqual(abs(top.blue - left.blue), 2)
        XCTAssertLessThanOrEqual(abs(bottom.red - right.red), 2)
        XCTAssertLessThanOrEqual(abs(bottom.green - right.green), 2)
        XCTAssertLessThanOrEqual(abs(bottom.blue - right.blue), 2)
    }

    func testWatermarkSettingsCodableRoundTrip() throws {
        let settings = WatermarkSettings(
            text: "Round Trip",
            position: .fullScreen,
            opacity: 0.42,
            fontSize: 33,
            rotation: 45,
            characterSpacing: 3,
            blockSpacing: 55,
            lineSpacing: 25,
            colorRed: 0.1,
            colorGreen: 0.2,
            colorBlue: 0.3
        )
        let data = try JSONEncoder().encode(settings)
        let decoded = try JSONDecoder().decode(WatermarkSettings.self, from: data)

        XCTAssertEqual(decoded.text, settings.text)
        XCTAssertEqual(decoded.position, settings.position)
        XCTAssertEqual(decoded.opacity, settings.opacity)
        XCTAssertEqual(decoded.rotation, settings.rotation)
        XCTAssertEqual(decoded.colorBlue, settings.colorBlue)
    }

    func testWatermarkPresetCodableRoundTrip() throws {
        let settings = WatermarkSettings(
            text: "Preset",
            position: .center,
            opacity: 0.8,
            fontSize: 28,
            rotation: 0,
            characterSpacing: 0,
            blockSpacing: 40,
            lineSpacing: 20,
            colorRed: 1,
            colorGreen: 1,
            colorBlue: 1
        )
        let preset = WatermarkPreset(name: "My Preset", settings: settings)
        let data = try JSONEncoder().encode(preset)
        let decoded = try JSONDecoder().decode(WatermarkPreset.self, from: data)

        XCTAssertEqual(decoded.id, preset.id)
        XCTAssertEqual(decoded.name, preset.name)
        XCTAssertEqual(decoded.settings.text, settings.text)
    }

    func testSettingsNormalizationClampsValues() {
        let settings = WatermarkSettings(
            text: "Clamp",
            position: .center,
            opacity: 2,
            fontSize: 5,
            rotation: -30,
            characterSpacing: 99,
            blockSpacing: -1,
            lineSpacing: 999,
            colorRed: -1,
            colorGreen: 2,
            colorBlue: 0.5
        ).normalized()

        XCTAssertEqual(settings.opacity, 1)
        XCTAssertEqual(settings.fontSize, 16)
        XCTAssertEqual(settings.rotation, 0)
        XCTAssertEqual(settings.characterSpacing, 20)
        XCTAssertEqual(settings.blockSpacing, 0)
        XCTAssertEqual(settings.lineSpacing, 200)
        XCTAssertEqual(settings.colorRed, 0)
        XCTAssertEqual(settings.colorGreen, 1)
        XCTAssertEqual(settings.colorBlue, 0.5)
    }

    func testLargeImageIsDownsampledForImport() throws {
        let source = solidImage(size: CGSize(width: 800, height: 600))
        let data = try XCTUnwrap(source.pngData())
        let small = try XCTUnwrap(ImageComposer.downsampledImage(from: data, maxPixelSize: 200))

        XCTAssertLessThanOrEqual(max(small.size.width, small.size.height), 200)
        XCTAssertGreaterThan(small.size.width, small.size.height)
    }

    private func twoToneImage() -> UIImage {
        let format = UIGraphicsImageRendererFormat.default()
        format.scale = 1
        let renderer = UIGraphicsImageRenderer(size: CGSize(width: 10, height: 8), format: format)
        return renderer.image { context in
            let cg = context.cgContext
            cg.setFillColor(UIColor.red.cgColor)
            cg.fill(CGRect(x: 0, y: 0, width: 5, height: 8))
            cg.setFillColor(UIColor.blue.cgColor)
            cg.fill(CGRect(x: 5, y: 0, width: 5, height: 8))
        }
    }

    private func rgba(_ image: UIImage, x: Int, y: Int) -> (red: Int, green: Int, blue: Int)? {
        guard let cgImage = image.cgImage else { return nil }
        let width = cgImage.width
        let height = cgImage.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let info = CGImageAlphaInfo.premultipliedLast.rawValue
        guard let context = CGContext(
            data: &pixels,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: info
        ) else { return nil }
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
        let index = (y * width + x) * 4
        return (Int(pixels[index]), Int(pixels[index + 1]), Int(pixels[index + 2]))
    }

    private func solidImage(size: CGSize) -> UIImage {
        UIGraphicsImageRenderer(size: size).image { context in
            UIColor.systemRed.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }
}
