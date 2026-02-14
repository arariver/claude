import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = TodoViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // 入力エリア
                HStack {
                    TextField("新しいタスクを入力...", text: $viewModel.newTodoTitle)
                        .textFieldStyle(.roundedBorder)
                        .onSubmit {
                            viewModel.addTodo()
                        }

                    Button(action: viewModel.addTodo) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(.blue)
                    }
                    .disabled(viewModel.newTodoTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                }
                .padding()

                Divider()

                // タスクリスト
                if viewModel.todos.isEmpty {
                    Spacer()
                    VStack(spacing: 12) {
                        Image(systemName: "checkmark.circle")
                            .font(.system(size: 60))
                            .foregroundStyle(.secondary)
                        Text("タスクがありません")
                            .font(.headline)
                            .foregroundStyle(.secondary)
                        Text("上の入力欄からタスクを追加してください")
                            .font(.subheadline)
                            .foregroundStyle(.tertiary)
                    }
                    Spacer()
                } else {
                    List {
                        ForEach(viewModel.todos) { todo in
                            TodoRowView(todo: todo) {
                                viewModel.toggleTodo(todo)
                            }
                        }
                        .onDelete(perform: viewModel.deleteTodo)
                    }
                    .listStyle(.plain)
                }
            }
            .navigationTitle("ToDoリスト")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                }
            }
        }
    }
}

#Preview {
    ContentView()
}
