import UIKit
import XCTest
@testable import XiaoWaiStudio

final class XiaoWaiStudioTests: XCTestCase {
    func testQRCodeGeneratorCreatesBitmap() throws {
        let image = try XCTUnwrap(QRCodeGenerator.make(content: "https://example.com"))
        XCTAssertGreaterThan(image.size.width, 100)
        XCTAssertEqual(image.size.width, image.size.height)
    }

    func testWatermarkPreservesCanvasSize() {
        let source = solidImage(size: CGSize(width: 640, height: 480))
        let output = ImageComposer.watermark(
            image: source,
            text: "测试水印",
            position: .bottomRight,
            opacity: 0.8,
            displayFontSize: 28
        )

        XCTAssertEqual(output.size, source.size)
    }

    func testBusinessCardHasExpectedExportSize() {
        let image = BusinessCardRenderer.render(draft: BusinessCardDraft(), theme: .ink)
        XCTAssertEqual(image.size, CGSize(width: 1200, height: 675))
    }

    func testMaterialStoreSaveAndDelete() throws {
        let root = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString, isDirectory: true)
        defer { try? FileManager.default.removeItem(at: root) }

        let store = MaterialStore(rootDirectory: root)
        let item = try store.save(
            image: solidImage(size: CGSize(width: 40, height: 40)),
            title: "测试素材",
            kind: .watermarkedImage
        )

        XCTAssertEqual(store.items, [item])
        XCTAssertNotNil(store.image(for: item))

        try store.delete(item)
        XCTAssertTrue(store.items.isEmpty)
    }

    private func solidImage(size: CGSize) -> UIImage {
        UIGraphicsImageRenderer(size: size).image { context in
            UIColor.systemRed.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }
}
