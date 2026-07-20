import SwiftUI
import UIKit

struct MaterialLibraryView: View {
    @EnvironmentObject private var store: MaterialStore
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Group {
                if store.items.isEmpty {
                    VStack(spacing: 14) {
                        Image(systemName: "tray")
                            .font(.system(size: 42, weight: .regular))
                            .foregroundStyle(.secondary)
                        Text("暂无素材")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(Color(uiColor: .systemGroupedBackground))
                } else {
                    List {
                        ForEach(store.items) { item in
                            NavigationLink {
                                MaterialDetailView(item: item)
                            } label: {
                                MaterialRow(item: item)
                            }
                            .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                            .listRowBackground(Color.clear)
                            .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                Button(role: .destructive) {
                                    delete(item)
                                } label: {
                                    Label("删除", systemImage: "trash")
                                }
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                    .background(Color(uiColor: .systemGroupedBackground))
                }
            }
            .navigationTitle("素材库")
            .alert("操作失败", isPresented: errorBinding) {
                Button("好", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )
    }

    private func delete(_ item: MaterialItem) {
        do {
            try store.delete(item)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

struct MaterialDetailView: View {
    @EnvironmentObject private var store: MaterialStore
    let item: MaterialItem

    private var image: UIImage? { store.image(for: item) }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                ImagePreview(image: image, emptyIcon: item.kind.iconName)

                VStack(alignment: .leading, spacing: 6) {
                    Text(item.title)
                        .font(.title3.weight(.semibold))
                    Label(item.kind.title, systemImage: item.kind.iconName)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(item.createdAt.formatted(date: .long, time: .shortened))
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                ExportActionBar(
                    image: image,
                    title: item.title,
                    kind: item.kind,
                    allowsLibrarySave: false
                )
            }
            .padding(16)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("素材详情")
        .navigationBarTitleDisplayMode(.inline)
    }
}
