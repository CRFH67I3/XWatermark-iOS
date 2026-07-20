import SwiftUI

struct SettingsView: View {
    @EnvironmentObject private var store: MaterialStore
    @State private var confirmsDeleteAll = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            Form {
                Section("存储") {
                    LabeledContent("本地素材", value: "\(store.items.count) 项")
                    Button(role: .destructive) {
                        confirmsDeleteAll = true
                    } label: {
                        Label("清空素材库", systemImage: "trash")
                    }
                    .disabled(store.items.isEmpty)
                }

                Section("应用") {
                    LabeledContent("版本", value: appVersion)
                    LabeledContent("处理方式", value: "本地")
                }
            }
            .navigationTitle("设置")
            .confirmationDialog(
                "确定清空全部本地素材？",
                isPresented: $confirmsDeleteAll,
                titleVisibility: .visible
            ) {
                Button("清空素材库", role: .destructive) {
                    deleteAll()
                }
                Button("取消", role: .cancel) {}
            }
            .alert("操作失败", isPresented: errorBinding) {
                Button("好", role: .cancel) {}
            } message: {
                Text(errorMessage ?? "")
            }
        }
    }

    private var appVersion: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String
        return [version, build.map { "(\($0))" }].compactMap { $0 }.joined(separator: " ")
    }

    private var errorBinding: Binding<Bool> {
        Binding(
            get: { errorMessage != nil },
            set: { if !$0 { errorMessage = nil } }
        )
    }

    private func deleteAll() {
        do {
            try store.deleteAll()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
