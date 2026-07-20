import SwiftUI
import UIKit

struct QRCodeEditorView: View {
    @State private var title = "联系二维码"
    @State private var content = "https://example.com"
    @State private var style: QRCodeStyle = .ink

    private var outputImage: UIImage? {
        QRCodeGenerator.make(
            content: content,
            foreground: style.foreground,
            background: .white
        )
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                ImagePreview(image: outputImage, emptyIcon: "qrcode")

                EditorSection(title: "内容") {
                    TextField("素材名称", text: $title)
                        .textFieldStyle(.roundedBorder)
                    TextField("链接或文字", text: $content, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .lineLimit(2...5)
                }

                EditorSection(title: "颜色") {
                    HStack(spacing: 16) {
                        ForEach(QRCodeStyle.allCases) { item in
                            Button {
                                style = item
                            } label: {
                                Circle()
                                    .fill(item.swatch)
                                    .frame(width: 36, height: 36)
                                    .overlay {
                                        if style == item {
                                            Image(systemName: "checkmark")
                                                .font(.caption.weight(.bold))
                                                .foregroundStyle(item == .paper ? .black : .white)
                                        }
                                    }
                                    .overlay {
                                        Circle().stroke(Color(uiColor: .separator), lineWidth: 0.5)
                                    }
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(item.title)
                        }
                    }
                }

                ExportActionBar(
                    image: outputImage,
                    title: title.isEmpty ? "二维码" : title,
                    kind: .qrCode
                )
            }
            .padding(16)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("二维码")
        .navigationBarTitleDisplayMode(.inline)
    }
}

private enum QRCodeStyle: String, CaseIterable, Identifiable {
    case ink
    case coral
    case forest
    case paper

    var id: String { rawValue }

    var title: String {
        switch self {
        case .ink: return "墨黑"
        case .coral: return "珊瑚红"
        case .forest: return "松绿色"
        case .paper: return "灰色"
        }
    }

    var foreground: UIColor {
        switch self {
        case .ink: return UIColor(red: 0.08, green: 0.09, blue: 0.10, alpha: 1)
        case .coral: return UIColor(red: 0.72, green: 0.10, blue: 0.08, alpha: 1)
        case .forest: return UIColor(red: 0.03, green: 0.30, blue: 0.25, alpha: 1)
        case .paper: return UIColor(red: 0.29, green: 0.31, blue: 0.34, alpha: 1)
        }
    }

    var swatch: Color { Color(uiColor: foreground) }
}
