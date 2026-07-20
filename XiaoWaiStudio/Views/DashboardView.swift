import SwiftUI
import UIKit

struct DashboardView: View {
    @EnvironmentObject private var store: MaterialStore

    private let columns = [
        GridItem(.flexible(), spacing: 12),
        GridItem(.flexible(), spacing: 12)
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    LazyVGrid(columns: columns, spacing: 12) {
                        NavigationLink {
                            WatermarkEditorView()
                        } label: {
                            ToolTile(title: "图片水印", icon: "text.below.photo", tint: AppPalette.coral)
                        }

                        NavigationLink {
                            QRCodeEditorView()
                        } label: {
                            ToolTile(title: "二维码", icon: "qrcode", tint: AppPalette.teal)
                        }

                        NavigationLink {
                            BusinessCardEditorView()
                        } label: {
                            ToolTile(title: "电子名片", icon: "person.text.rectangle", tint: AppPalette.gold)
                        }
                    }

                    if !store.items.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            Text("最近素材")
                                .font(.title3.weight(.semibold))

                            ForEach(Array(store.items.prefix(4))) { item in
                                NavigationLink {
                                    MaterialDetailView(item: item)
                                } label: {
                                    MaterialRow(item: item)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }
                .padding(16)
            }
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("小歪工作台")
        }
    }
}

private struct ToolTile: View {
    let title: String
    let icon: String
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 25, weight: .semibold))
                    .foregroundStyle(tint)
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.caption.weight(.bold))
                    .foregroundStyle(.tertiary)
            }

            Text(title)
                .font(.headline)
                .foregroundStyle(.primary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, minHeight: 112, alignment: .leading)
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay {
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color(uiColor: .separator), lineWidth: 0.5)
        }
    }
}

struct MaterialRow: View {
    @EnvironmentObject private var store: MaterialStore
    let item: MaterialItem

    var body: some View {
        HStack(spacing: 12) {
            Group {
                if let image = store.image(for: item) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                } else {
                    Image(systemName: item.kind.iconName)
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 52, height: 52)
            .background(Color(uiColor: .tertiarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 6))

            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.body.weight(.medium))
                    .lineLimit(1)
                Text(item.createdAt.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.caption.weight(.bold))
                .foregroundStyle(.tertiary)
        }
        .padding(10)
        .background(Color(uiColor: .secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}
