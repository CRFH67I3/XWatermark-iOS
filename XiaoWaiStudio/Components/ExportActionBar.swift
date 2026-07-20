import Photos
import SwiftUI
import UIKit

struct ExportActionBar: View {
    let image: UIImage?
    let title: String
    let kind: MaterialKind
    var allowsLibrarySave = true

    @EnvironmentObject private var store: MaterialStore
    @State private var sharePayload: SharePayload?
    @State private var statusMessage: String?

    var body: some View {
        HStack(spacing: 8) {
            if allowsLibrarySave {
                actionButton(title: "存入素材", systemImage: "tray.and.arrow.down", prominent: true) {
                    saveToLibrary()
                }
            }
            actionButton(title: "存入照片", systemImage: "square.and.arrow.down") {
                saveToPhotos()
            }
            actionButton(title: "分享", systemImage: "square.and.arrow.up") {
                if let image {
                    sharePayload = SharePayload(image: image)
                }
            }
        }
        .disabled(image == nil)
        .sheet(item: $sharePayload) { payload in
            ActivityView(activityItems: [payload.image])
        }
        .alert("提示", isPresented: statusBinding) {
            Button("好", role: .cancel) {}
        } message: {
            Text(statusMessage ?? "")
        }
    }

    private var statusBinding: Binding<Bool> {
        Binding(
            get: { statusMessage != nil },
            set: { if !$0 { statusMessage = nil } }
        )
    }

    private func actionButton(
        title: String,
        systemImage: String,
        prominent: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .font(.subheadline.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity, minHeight: 44)
        }
        .buttonStyle(ExportButtonStyle(prominent: prominent))
    }

    private func saveToLibrary() {
        guard let image else { return }
        do {
            try store.save(image: image, title: title, kind: kind)
            statusMessage = "已存入素材库。"
        } catch {
            statusMessage = error.localizedDescription
        }
    }

    private func saveToPhotos() {
        guard let image else { return }
        PhotoLibrarySaver.save(image) { result in
            switch result {
            case .success:
                statusMessage = "已存入照片。"
            case .failure(let error):
                statusMessage = error.localizedDescription
            }
        }
    }
}

private struct ExportButtonStyle: ButtonStyle {
    let prominent: Bool
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(prominent ? Color.white : Color.primary)
            .padding(.horizontal, 6)
            .background(
                prominent
                    ? AppPalette.coral
                    : Color(uiColor: .secondarySystemGroupedBackground)
            )
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay {
                RoundedRectangle(cornerRadius: 8)
                    .stroke(prominent ? Color.clear : Color(uiColor: .separator), lineWidth: 0.5)
            }
            .opacity(isEnabled ? (configuration.isPressed ? 0.72 : 1) : 0.42)
    }
}

private struct SharePayload: Identifiable {
    let id = UUID()
    let image: UIImage
}

struct ActivityView: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

enum PhotoLibrarySaver {
    static func save(_ image: UIImage, completion: @escaping (Result<Void, Error>) -> Void) {
        PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
            guard status == .authorized || status == .limited else {
                DispatchQueue.main.async {
                    completion(.failure(PhotoLibraryError.permissionDenied))
                }
                return
            }

            PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            } completionHandler: { success, error in
                DispatchQueue.main.async {
                    if success {
                        completion(.success(()))
                    } else {
                        completion(.failure(error ?? PhotoLibraryError.saveFailed))
                    }
                }
            }
        }
    }
}

enum PhotoLibraryError: LocalizedError {
    case permissionDenied
    case saveFailed

    var errorDescription: String? {
        switch self {
        case .permissionDenied: return "没有照片写入权限。"
        case .saveFailed: return "照片保存失败。"
        }
    }
}
