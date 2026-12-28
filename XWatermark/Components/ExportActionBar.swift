import Photos
import SwiftUI
import UIKit

struct ExportActionBar: View {
    let image: UIImage?
    let onSavePreset: () -> Void
    let onApplyPreset: () -> Void

    @State private var statusMessage: String?

    var body: some View {
        VStack(spacing: 8) {
            actionButton(title: NSLocalizedString("Save to Photos", comment: ""), systemImage: "square.and.arrow.down", prominent: true) {
                saveToPhotos()
            }
            .disabled(image == nil)

            HStack(spacing: 8) {
                actionButton(title: NSLocalizedString("Save Preset", comment: ""), systemImage: "bookmark") {
                    onSavePreset()
                }
                actionButton(title: NSLocalizedString("Apply Preset", comment: ""), systemImage: "bookmark.fill") {
                    onApplyPreset()
                }
            }
        }
        .alert(NSLocalizedString("Notice", comment: ""), isPresented: statusBinding) {
            Button(NSLocalizedString("OK", comment: ""), role: .cancel) {}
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

    private func saveToPhotos() {
        guard let image else { return }
        PhotoLibrarySaver.save(image) { result in
            switch result {
            case .success:
                statusMessage = NSLocalizedString("Saved to Photos.", comment: "")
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
        case .permissionDenied: return NSLocalizedString("Photo library write permission is missing.", comment: "")
        case .saveFailed: return NSLocalizedString("Failed to save the photo.", comment: "")
        }
    }
}
