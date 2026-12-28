import Combine
import Foundation
import PhotosUI
import SwiftUI
import UIKit

struct WatermarkEditorView: View {
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var sourceImage: UIImage?
    @State private var outputImage: UIImage?
    @State private var watermarkText = NSLocalizedString("Default Watermark Text", comment: "")
    @State private var position: WatermarkPosition = .bottomRight
    @State private var opacity = 0.86
    @State private var fontSize = 28.0
    @State private var textColor = Color.white
    @State private var rotation = 0.0
    @State private var characterSpacing = 0.0
    @State private var blockSpacing = 40.0
    @State private var lineSpacing = 20.0
    @State private var errorMessage: String?
    @State private var presets: [WatermarkPreset] = []
    @State private var presetName = ""
    @State private var isSavingPreset = false
    @State private var isShowingPresetList = false
    @State private var presetErrorMessage: String?
    @State private var pendingRender: Task<Void, Never>?
    @State private var photoLoadToken = UUID()

    var body: some View {
        VStack(spacing: 0) {
            previewArea

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Label(NSLocalizedString("Select Photo", comment: ""), systemImage: "photo.on.rectangle")
                            .font(.body.weight(.semibold))
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.borderedProminent)

                    EditorSection(title: NSLocalizedString("Watermark", comment: "")) {
                        TextField(NSLocalizedString("Watermark Text", comment: ""), text: $watermarkText, axis: .vertical)
                            .textFieldStyle(.roundedBorder)
                            .lineLimit(1...3)

                        ColorPicker(NSLocalizedString("Font Color", comment: ""), selection: $textColor, supportsOpacity: false)

                        HStack {
                            Text(NSLocalizedString("Position", comment: ""))
                            Spacer()
                            Picker(NSLocalizedString("Position", comment: ""), selection: $position) {
                                ForEach(WatermarkPosition.allCases) { position in
                                    Text(position.title).tag(position)
                                }
                            }
                            .pickerStyle(.menu)
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(NSLocalizedString("Direction", comment: ""))
                                Spacer()
                                Text("\(Int(rotation))°")
                                    .foregroundStyle(.secondary)
                            }
                            Slider(value: $rotation, in: 0...180, step: 1)
                                .accessibilityLabel(NSLocalizedString("Direction", comment: ""))
                        }

                        if position == .fullScreen {
                            VStack(alignment: .leading, spacing: 12) {
                                Text(NSLocalizedString("Density", comment: ""))
                                    .font(.subheadline.weight(.semibold))

                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(NSLocalizedString("Character Spacing", comment: ""))
                                        Spacer()
                                        Text("\(Int(characterSpacing))")
                                            .foregroundStyle(.secondary)
                                    }
                                    Slider(value: $characterSpacing, in: 0...20, step: 1)
                                        .accessibilityLabel(NSLocalizedString("Character Spacing", comment: ""))
                                }

                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(NSLocalizedString("Block Spacing", comment: ""))
                                        Spacer()
                                        Text("\(Int(blockSpacing))")
                                            .foregroundStyle(.secondary)
                                    }
                                    Slider(value: $blockSpacing, in: 0...200, step: 5)
                                        .accessibilityLabel(NSLocalizedString("Block Spacing", comment: ""))
                                }

                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(NSLocalizedString("Line Spacing", comment: ""))
                                        Spacer()
                                        Text("\(Int(lineSpacing))")
                                            .foregroundStyle(.secondary)
                                    }
                                    Slider(value: $lineSpacing, in: 0...200, step: 5)
                                        .accessibilityLabel(NSLocalizedString("Line Spacing", comment: ""))
                                }
                            }
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(NSLocalizedString("Font Size", comment: ""))
                                Spacer()
                                Text("\(Int(fontSize))")
                                    .foregroundStyle(.secondary)
                            }
                            Slider(value: $fontSize, in: 16...56, step: 1)
                                .accessibilityLabel(NSLocalizedString("Font Size", comment: ""))
                        }

                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text(NSLocalizedString("Opacity", comment: ""))
                                Spacer()
                                Text("\(Int(opacity * 100))%")
                                    .foregroundStyle(.secondary)
                            }
                            Slider(value: $opacity, in: 0...1, step: 0.05)
                                .accessibilityLabel(NSLocalizedString("Opacity", comment: ""))
                        }
                    }

                    ExportActionBar(
                        image: outputImage,
                        onSavePreset: {
                            presetName = suggestedPresetName()
                            isSavingPreset = true
                        },
                        onApplyPreset: {
                            isShowingPresetList = true
                        }
                    )
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
            }
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .toolbar(.hidden, for: .navigationBar)
        .onAppear {
            restoreSession()
            presets = WatermarkPresetStore.load()
        }
        .onReceive(NotificationCenter.default.publisher(for: .watermarkCacheCleared)) { _ in
            resetSession()
        }
        .onDisappear {
            pendingRender?.cancel()
        }
        .onChange(of: selectedPhoto) { item in
            loadPhoto(item)
        }
        .onChange(of: watermarkText) { _ in scheduleRender() }
        .onChange(of: position) { _ in scheduleRender() }
        .onChange(of: opacity) { _ in scheduleRender() }
        .onChange(of: fontSize) { _ in scheduleRender() }
        .onChange(of: textColor) { _ in scheduleRender() }
        .onChange(of: rotation) { _ in scheduleRender() }
        .onChange(of: characterSpacing) { _ in scheduleRender() }
        .onChange(of: blockSpacing) { _ in scheduleRender() }
        .onChange(of: lineSpacing) { _ in scheduleRender() }
        .alert(NSLocalizedString("Unable to Load Photo", comment: ""), isPresented: errorBinding) {
            Button(NSLocalizedString("OK", comment: ""), role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
        .alert(NSLocalizedString("Save Preset", comment: ""), isPresented: $isSavingPreset) {
            TextField(NSLocalizedString("Preset Name", comment: ""), text: $presetName)
            Button(NSLocalizedString("Save", comment: "")) {
                savePreset()
            }
            Button(NSLocalizedString("Cancel", comment: ""), role: .cancel) {
                presetName = ""
            }
        } message: {
            Text(NSLocalizedString("Enter a name for this watermark preset.", comment: ""))
        }
        .alert(NSLocalizedString("Notice", comment: ""), isPresented: presetErrorBinding) {
            Button(NSLocalizedString("OK", comment: ""), role: .cancel) {}
        } message: {
            Text(presetErrorMessage ?? "")
        }
        .sheet(isPresented: $isShowingPresetList) {
            WatermarkPresetListView(
                presets: presets,
                onApply: applyPreset,
                onDelete: deletePreset
            )
        }
    }

    private var previewArea: some View {
        ZStack(alignment: .topTrailing) {
            ImagePreview(image: outputImage, onRotate: rotatePhotoClockwise)

            NavigationLink {
                SettingsView()
            } label: {
                Image(systemName: "gearshape")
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
            .padding(12)
            .accessibilityLabel(NSLocalizedString("Settings", comment: ""))
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .background(Color(uiColor: .systemGroupedBackground))
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )
    }

    private var presetErrorBinding: Binding<Bool> {
        Binding(
            get: { presetErrorMessage != nil },
            set: { if !$0 { presetErrorMessage = nil } }
        )
    }

    private func loadPhoto(_ item: PhotosPickerItem?) {
        guard let item else { return }
        let token = UUID()
        photoLoadToken = token
        Task {
            do {
                guard let data = try await item.loadTransferable(type: Data.self),
                      let image = ImageComposer.downsampledImage(from: data) else {
                    throw PhotoLoadError.invalidImage
                }
                await MainActor.run {
                    guard photoLoadToken == token else { return }
                    sourceImage = image
                    WatermarkSessionStore.saveSourceImage(image)
                    renderWatermark()
                }
            } catch {
                await MainActor.run {
                    guard photoLoadToken == token else { return }
                    errorMessage = error.localizedDescription
                }
            }
        }
    }

    private func scheduleRender() {
        pendingRender?.cancel()
        pendingRender = Task { @MainActor in
            try? await Task.sleep(nanoseconds: 120_000_000)
            guard !Task.isCancelled else { return }
            renderWatermark()
        }
    }

    private func rotatePhotoClockwise() {
        guard let sourceImage = sourceImage else { return }
        let rotated = ImageComposer.rotatedClockwise(sourceImage)
        self.sourceImage = rotated
        WatermarkSessionStore.saveSourceImage(rotated)
        renderWatermark()
    }

    private func renderWatermark() {
        guard let sourceImage else { return }
        outputImage = ImageComposer.watermark(
            image: sourceImage,
            text: watermarkText,
            position: position,
            opacity: CGFloat(opacity),
            displayFontSize: CGFloat(fontSize),
            textColor: UIColor(textColor),
            rotationDegrees: rotation,
            characterSpacing: characterSpacing,
            blockSpacing: blockSpacing,
            lineSpacing: lineSpacing
        )
        persistSession()
    }

    private func currentSettings() -> WatermarkSettings {
        var red: CGFloat = 1
        var green: CGFloat = 1
        var blue: CGFloat = 1
        var alpha: CGFloat = 1
        let resolvedColor = UIColor(textColor).resolvedColor(with: UITraitCollection.current)
        if !resolvedColor.getRed(&red, green: &green, blue: &blue, alpha: &alpha) {
            red = 1
            green = 1
            blue = 1
        }

        return WatermarkSettings(
            text: watermarkText,
            position: position,
            opacity: opacity,
            fontSize: fontSize,
            rotation: rotation,
            characterSpacing: characterSpacing,
            blockSpacing: blockSpacing,
            lineSpacing: lineSpacing,
            colorRed: Double(red),
            colorGreen: Double(green),
            colorBlue: Double(blue)
        )
    }

    private func persistSession() {
        guard sourceImage != nil else { return }
        WatermarkSessionStore.save(settings: currentSettings(), outputImage: outputImage)
    }

    private func restoreSession() {
        guard sourceImage == nil,
              let settings = WatermarkSessionStore.loadSettings(),
              let image = WatermarkSessionStore.loadSourceImage()
        else { return }

        sourceImage = image
        applySettings(settings)
        outputImage = WatermarkSessionStore.loadOutputImage() ?? ImageComposer.watermark(
            image: image,
            text: settings.text,
            position: settings.position,
            opacity: CGFloat(settings.opacity),
            displayFontSize: CGFloat(settings.fontSize),
            textColor: UIColor(
                red: CGFloat(settings.colorRed),
                green: CGFloat(settings.colorGreen),
                blue: CGFloat(settings.colorBlue),
                alpha: 1
            ),
            rotationDegrees: min(180, max(0, settings.rotation)),
            characterSpacing: settings.characterSpacing,
            blockSpacing: settings.blockSpacing,
            lineSpacing: settings.lineSpacing
        )
    }

    private func applySettings(_ settings: WatermarkSettings) {
        let settings = settings.normalized()
        watermarkText = settings.text
        position = settings.position
        opacity = settings.opacity
        fontSize = settings.fontSize
        rotation = settings.rotation
        characterSpacing = settings.characterSpacing
        blockSpacing = settings.blockSpacing
        lineSpacing = settings.lineSpacing
        textColor = Color(uiColor: UIColor(
            red: CGFloat(settings.colorRed),
            green: CGFloat(settings.colorGreen),
            blue: CGFloat(settings.colorBlue),
            alpha: 1
        ))
    }

    private func suggestedPresetName() -> String {
        var index = presets.count + 1
        while presets.contains(where: { $0.name == "\(NSLocalizedString("Preset", comment: "")) \(index)" }) {
            index += 1
        }
        return "\(NSLocalizedString("Preset", comment: "")) \(index)"
    }

    private func savePreset() {
        let name = presetName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else {
            presetErrorMessage = NSLocalizedString("Enter a preset name.", comment: "")
            return
        }
        do {
            try WatermarkPresetStore.add(name: name, settings: currentSettings())
            presets = WatermarkPresetStore.load()
        } catch {
            presetErrorMessage = error.localizedDescription
        }
        presetName = ""
    }

    private func deletePreset(_ preset: WatermarkPreset) throws {
        try WatermarkPresetStore.delete(id: preset.id)
        presets = WatermarkPresetStore.load()
    }

    private func applyPreset(_ preset: WatermarkPreset) {
        applySettings(preset.settings)
        scheduleRender()
    }

    private func resetSession() {
        sourceImage = nil
        outputImage = nil
        selectedPhoto = nil
        watermarkText = NSLocalizedString("Default Watermark Text", comment: "")
        position = .bottomRight
        opacity = 0.86
        fontSize = 28
        textColor = .white
        rotation = 0
        characterSpacing = 0
        blockSpacing = 40
        lineSpacing = 20
        errorMessage = nil
    }
}

struct WatermarkPresetListView: View {
    @Environment(\.dismiss) private var dismiss
    let presets: [WatermarkPreset]
    let onApply: (WatermarkPreset) -> Void
    let onDelete: (WatermarkPreset) throws -> Void
    @State private var deleteErrorMessage: String?

    var body: some View {
        NavigationStack {
            Group {
                if presets.isEmpty {
                    VStack(spacing: 10) {
                        Image(systemName: "bookmark.slash")
                            .font(.system(size: 34))
                        Text(NSLocalizedString("No presets yet", comment: ""))
                            .font(.headline)
                        Text(NSLocalizedString("Save a preset from the editor to reuse it on another photo.", comment: ""))
                            .font(.subheadline)
                            .multilineTextAlignment(.center)
                    }
                    .foregroundStyle(.secondary)
                    .padding(24)
                } else {
                    List {
                        ForEach(presets) { preset in
                            Button {
                                onApply(preset)
                                dismiss()
                            } label: {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(preset.name)
                                        .font(.body.weight(.semibold))
                                    Text("\(preset.settings.position.title) | \(NSLocalizedString("Font Size", comment: "")) \(Int(preset.settings.fontSize)) | \(Int(preset.settings.opacity * 100))%")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                            }
                            .buttonStyle(.plain)
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    do {
                                        try onDelete(preset)
                                    } catch {
                                        deleteErrorMessage = error.localizedDescription
                                    }
                                } label: {
                                    Label(NSLocalizedString("Delete", comment: ""), systemImage: "trash")
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle(NSLocalizedString("Presets", comment: ""))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(NSLocalizedString("Close", comment: "")) {
                        dismiss()
                    }
                }
            }
            .alert(NSLocalizedString("Notice", comment: ""), isPresented: deleteErrorBinding) {
                Button(NSLocalizedString("OK", comment: ""), role: .cancel) {}
            } message: {
                Text(deleteErrorMessage ?? "")
            }
        }
    }

    private var deleteErrorBinding: Binding<Bool> {
        Binding(
            get: { deleteErrorMessage != nil },
            set: { if !$0 { deleteErrorMessage = nil } }
        )
    }
}

private enum PhotoLoadError: LocalizedError {
    case invalidImage

    var errorDescription: String? { NSLocalizedString("The selected file is not a valid image.", comment: "") }
}
