import SwiftUI

struct ContentView: View {
    @StateObject private var vm = ScriptListViewModel()

    var body: some View {
        NavigationStack {
            Group {
                if vm.scripts.isEmpty {
                    emptyState
                } else {
                    List {
                        ForEach(vm.scripts) { script in
                            NavigationLink(destination: ScriptEditView(script: script, listVM: vm)) {
                                scriptRow(script)
                            }
                        }
                        .onDelete(perform: vm.delete)
                    }
                }
            }
            .navigationTitle("プロンプター")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    EditButton()
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        vm.addScript()
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
        }
    }

    @ViewBuilder
    private func scriptRow(_ script: Script) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(script.title)
                .font(.headline)
            HStack(spacing: 12) {
                Label("\(script.targetMinutes)分", systemImage: "clock")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if !script.content.isEmpty {
                    Text(script.content)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                }
            }
        }
        .padding(.vertical, 4)
    }

    private var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "mic.circle.fill")
                .font(.system(size: 72))
                .foregroundStyle(.blue.opacity(0.7))
            Text("原稿がありません")
                .font(.title2.bold())
            Text("右上の + ボタンで原稿を追加してください")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}
