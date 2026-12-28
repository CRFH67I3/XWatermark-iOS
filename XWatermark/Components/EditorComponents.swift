import SwiftUI
import UIKit

struct EditorSection<Content: View>: View {
    let title: String
    let content: Content

    init(title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
            content
        }
    }
}

struct ImagePreview: View {
    let image: UIImage?
    var emptyIcon = "photo"
    var onRotate: (() -> Void)? = nil

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color(uiColor: .secondarySystemGroupedBackground))
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color(uiColor: .separator), lineWidth: 0.5)

            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .padding(8)
            } else {
                Image(systemName: emptyIcon)
                    .font(.system(size: 38, weight: .regular))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .aspectRatio(4 / 3, contentMode: .fit)
        .overlay(alignment: .bottomTrailing) {
            if let onRotate = onRotate {
                Button(action: onRotate) {
                    Image(systemName: "rotate.right")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.primary)
                        .frame(width: 44, height: 44)
                        .background(.ultraThinMaterial, in: Circle())
                        .overlay {
                            Circle()
                                .stroke(Color(uiColor: .separator), lineWidth: 0.5)
                        }
                }
                .buttonStyle(.plain)
                .disabled(image == nil)
                .opacity(image == nil ? 0.45 : 1)
                .padding(12)
                .accessibilityLabel(NSLocalizedString("Rotate photo clockwise", comment: ""))
            }
        }
    }
}
