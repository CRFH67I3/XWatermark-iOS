import PhotosUI
import SwiftUI
import UIKit

struct WatermarkEditorView: View {
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var sourceImage: UIImage?
    @State private var outputImage: UIImage?
    @State private var watermarkText = "小歪工作台"
    @State private var position: WatermarkPosition = .bottomRight
    @State private var opacity = 0.86
    @State private var fontSize = 28.0
    @State private var textColor = Color.white
    @State private var rotation = 0.0
    @State private var density = 5.0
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
                        VStack(alignment: .leading, spacing: 6) {
                            HStack {
                                Text("密集度")
                                Spacer()
                                Text("\(Int(density))")
                                    .foregroundStyle(.secondary)
                            }
                            Slider(value: $density, in: 1...10, step: 1)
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
                        Slider(value: $opacity, in: 0.2...1, step: 0.05)
                    }
                }

                ExportActionBar(
                    image: outputImage,
                    title: watermarkText.isEmpty ? "水印图片" : watermarkText,
                    kind: .watermarkedImage
                )
            }
            .padding(16)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("图片水印")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: selectedPhoto) { item in
            loadPhoto(item)
        }
        .onChange(of: watermarkText) { _ in renderWatermark() }
        .onChange(of: position) { _ in renderWatermark() }
        .onChange(of: opacity) { _ in renderWatermark() }
        .onChange(of: fontSize) { _ in renderWatermark() }
        .onChange(of: textColor) { _ in renderWatermark() }
        .onChange(of: rotation) { _ in renderWatermark() }
        .onChange(of: density) { _ in renderWatermark() }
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
                    outputImage = ImageComposer.watermark(
                        image: image,
                        text: watermarkText,
                        position: position,
                        opacity: CGFloat(opacity),
                        displayFontSize: CGFloat(fontSize),
                        textColor: UIColor(textColor),
                        rotationDegrees: rotation,
                        density: density
                    )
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
            density: density
        )
    }
}

private enum PhotoLoadError: LocalizedError {
    case invalidImage

    var errorDescription: String? { "所选文件不是可用的图片。" }
}
