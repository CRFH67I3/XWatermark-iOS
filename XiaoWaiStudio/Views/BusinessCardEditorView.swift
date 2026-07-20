import SwiftUI
import UIKit

struct BusinessCardEditorView: View {
    @State private var draft = BusinessCardDraft()
    @State private var theme: CardTheme = .ink

    var body: some View {
        let outputImage = BusinessCardRenderer.render(draft: draft, theme: theme)

        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                Image(uiImage: outputImage)
                    .resizable()
                    .scaledToFit()
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay {
                        RoundedRectangle(cornerRadius: 8)
                            .stroke(Color(uiColor: .separator), lineWidth: 0.5)
                    }

                EditorSection(title: "名片资料") {
                    TextField("姓名", text: $draft.name)
                        .textFieldStyle(.roundedBorder)
                    TextField("职位", text: $draft.role)
                        .textFieldStyle(.roundedBorder)
                    TextField("公司", text: $draft.company)
                        .textFieldStyle(.roundedBorder)
                    TextField("电话", text: $draft.phone)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.phonePad)
                    TextField("邮箱", text: $draft.email)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.emailAddress)
                        .textInputAutocapitalization(.never)
                    TextField("网站", text: $draft.website)
                        .textFieldStyle(.roundedBorder)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                }

                EditorSection(title: "主题") {
                    HStack(spacing: 16) {
                        ForEach(CardTheme.allCases) { item in
                            Button {
                                theme = item
                            } label: {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(item.swatch)
                                    .frame(width: 54, height: 36)
                                    .overlay {
                                        if theme == item {
                                            Image(systemName: "checkmark")
                                                .font(.caption.weight(.bold))
                                                .foregroundStyle(item == .coral ? .black : .white)
                                        }
                                    }
                                    .overlay {
                                        RoundedRectangle(cornerRadius: 6)
                                            .stroke(Color(uiColor: .separator), lineWidth: 0.5)
                                    }
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel(item.title)
                        }
                    }
                }

                ExportActionBar(
                    image: outputImage,
                    title: draft.name.isEmpty ? "电子名片" : "\(draft.name)的名片",
                    kind: .businessCard
                )
            }
            .padding(16)
        }
        .background(Color(uiColor: .systemGroupedBackground))
        .navigationTitle("电子名片")
        .navigationBarTitleDisplayMode(.inline)
    }
}
