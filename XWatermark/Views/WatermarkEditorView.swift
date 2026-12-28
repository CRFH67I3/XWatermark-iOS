import Combine
import Foundation
import PhotosUI
import SwiftUI
import UIKit

struct WatermarkEditorView: View {
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var sourceImage: UIImage?
    @State private var outputImage: UIImage?
    @State private var watermarkText = "X水印"
    @State private var position: WatermarkPosition = .bottomRight
    @State private var opacity = 0.86
    @State private var fontSize = 28.0
    @State private var textColor = Color.white
    @State private var rotation = 0.0
    @State private var characterSpacing = 0.0
    @State private var blockSpacing = 40.0
    @State private var lineSpacing = 20.0
    @State private var errorMessage: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                ImagePreview(image: outputImage)

                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                    Label("选择图片", systemImage: "photo.on.rectangle")
                        .font(.body.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 44)
                }
                .buttonStyle(.borderedProminent)

                EditorSection(title: "水印") {
                    TextField("水印文字", text: $watermarkText, axis: .vertical)
                        .textFieldStyle(.roundedBorder)
                        .lineLimit(1...3)

                    ColorPicker("字体颜色", selection: $textColor, supportsOpacity: false)

                    HStack {
                        Text("位置")
                        Spacer()
                        Picker("位置", selection: $position) {
                            ForEach(WatermarkPosition.allCases) { position in
                                Text(position.title).tag(position)
                            }
                        }
                        .pickerStyle(.menu)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("方向")
                            Spacer()
                            Text("\(Int(rotation))°")
                                .foregroundStyle(.secondary)
                        }
                        Slider(value: $rotation, in: -180...180, step: 1)
                    }

                    if position == .fullScreen {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("密集度")
                                .font(.subheadline.weight(.semibold))

                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text("字间隔")
                                    Spacer()
                                    Text("\(Int(characterSpacing))")
                                        .foregroundStyle(.secondary)
                                }
                                Slider(value: $characterSpacing, in: 0...20, step: 1)
                            }

                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text("段间隔")
                                    Spacer()
                                    Text("\(Int(blockSpacing))")
                                        .foregroundStyle(.secondary)
                                }
                                Slider(value: $blockSpacing, in: 0...200, step: 5)
                            }

                            VStack(alignment: .leading, spacing: 6) {
                                HStack {
                                    Text("行间隔")
                                    Spacer()
                                    Text("\(Int(lineSpacing))")
                                        .foregroundStyle(.secondary)
                                }
                                Slider(value: $lineSpacing, in: 0...200, step: 5)
                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("字号")
                            Spacer()
                            Text("\(Int(fontSize))")
                                .foregroundStyle(.secondary)
                        }
                        Slider(value: $fontSize, in: 16...56, step: 1)
                    }

                    VStack(alignment: .leading, spacing: 6) {
                        HStack {
                            Text("不透明度")
                            Spacer()
                            Text("\(Int(opacity * 100))%")
                                .foregroundStyle(.secondary)
                        }
                        Slider(value: $opacity, in: 0...1, step: 0.05)
                    }
                }

                ExportActionBar(image: outputImage)
            }
            .padding(16)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("图片水印")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { restoreSession() }
        .onReceive(NotificationCenter.default.publisher(for: .watermarkCacheCleared)) { _ in
            resetSession()
        }
        .onChange(of: selectedPhoto) { item in
            loadPhoto(item)
        }
        .onChange(of: watermarkText) { _ in renderWatermark() }
        .onChange(of: position) { _ in renderWatermark() }
        .onChange(of: opacity) { _ in renderWatermark() }
        .onChange(of: fontSize) { _ in renderWatermark() }
        .onChange(of: textColor) { _ in renderWatermark() }
        .onChange(of: rotation) { _ in renderWatermark() }
        .onChange(of: characterSpacing) { _ in renderWatermark() }
        .onChange(of: blockSpacing) { _ in renderWatermark() }
        .onChange(of: lineSpacing) { _ in renderWatermark() }
        .alert("无法载入图片", isPresented: errorBinding) {
            Button("好", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )
    }

    private func loadPhoto(_ item: PhotosPickerItem?) {
        guard let item else { return }
        Task {
            do {
                guard let data = try await item.loadTransferable(type: Data.self),
                      let image = UIImage(data: data) else {
                    throw PhotoLoadError.invalidImage
                }
                await MainActor.run {
                    sourceImage = image
                    WatermarkSessionStore.saveSourceImage(image)
                    renderWatermark()
                }
            } catch {
                await MainActor.run {
                    errorMessage = error.localizedDescription
                }
            }
        }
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
        UIColor(textColor).getRed(&red, green: &green, blue: &blue, alpha: &alpha)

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
        guard let sourceImage else { return }
        WatermarkSessionStore.save(settings: currentSettings(), outputImage: outputImage)
    }

    private func restoreSession() {
        guard sourceImage == nil,
              let settings = WatermarkSessionStore.loadSettings(),
              let image = WatermarkSessionStore.loadSourceImage()
        else { return }

        sourceImage = image
        watermarkText = settings.text
        position = settings.position
        opacity = settings.opacity
        fontSize = settings.fontSize
        rotation = settings.rotation
        characterSpacing = settings.characterSpacing
        blockSpacing = settings.blockSpacing
        lineSpacing = settings.lineSpacing

        let restoredColor = UIColor(
            red: CGFloat(settings.colorRed),
            green: CGFloat(settings.colorGreen),
            blue: CGFloat(settings.colorBlue),
            alpha: 1
        )
        textColor = Color(uiColor: restoredColor)
        outputImage = WatermarkSessionStore.loadOutputImage() ?? ImageComposer.watermark(
            image: image,
            text: settings.text,
            position: settings.position,
            opacity: CGFloat(settings.opacity),
            displayFontSize: CGFloat(settings.fontSize),
            textColor: restoredColor,
            rotationDegrees: settings.rotation,
            characterSpacing: settings.characterSpacing,
            blockSpacing: settings.blockSpacing,
            lineSpacing: settings.lineSpacing
        )
    }

    private func resetSession() {
        sourceImage = nil
        outputImage = nil
        selectedPhoto = nil
        watermarkText = "X水印"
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

private enum PhotoLoadError: LocalizedError {
    case invalidImage

    var errorDescription: String? { "所选文件不是可用的图片。" }
}
