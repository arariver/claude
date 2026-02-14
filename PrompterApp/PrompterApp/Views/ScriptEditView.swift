import SwiftUI

struct ScriptEditView: View {
    @State private var script: Script
    @ObservedObject var listVM: ScriptListViewModel
    @State private var showPrompter = false
    @FocusState private var isContentFocused: Bool

    init(script: Script, listVM: ScriptListViewModel) {
        _script = State(initialValue: script)
        self.listVM = listVM
    }

    var body: some View {
        VStack(spacing: 0) {
            // Word/character count
            HStack {
                Spacer()
                Text("\(script.content.count)文字")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
                    .padding(.horizontal)
                    .padding(.top, 4)
            }

            // Content editor
            TextEditor(text: $script.content)
                .font(.body)
                .padding(.horizontal, 8)
                .focused($isContentFocused)
                .onChange(of: script.content) {
                    listVM.update(script)
                }

            Divider()

            // Target time
            HStack {
                Label("目標時間", systemImage: "clock")
                    .foregroundStyle(.secondary)
                Spacer()
                Stepper("\(script.targetMinutes)分", value: $script.targetMinutes, in: 1...120)
                    .fixedSize()
                    .onChange(of: script.targetMinutes) {
                        listVM.update(script)
                    }
            }
            .padding(.horizontal)
            .padding(.vertical, 10)

            // Launch button
            Button {
                showPrompter = true
            } label: {
                Label("プロンプター開始", systemImage: "play.circle.fill")
                    .font(.headline)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(Color.blue)
                    .foregroundStyle(.white)
            }
        }
        .navigationTitle($script.title)
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: script.title) {
            listVM.update(script)
        }
        .fullScreenCover(isPresented: $showPrompter) {
            PrompterView(script: script)
        }
        .onAppear {
            if script.content.isEmpty {
                isContentFocused = true
            }
        }
    }
}
