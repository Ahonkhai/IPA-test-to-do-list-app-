import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: TodoStore
    @State private var newTitle = ""
    @FocusState private var fieldFocused: Bool

    private var remaining: Int { store.items.filter { !$0.isDone }.count }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    HStack {
                        TextField("Add a task…", text: $newTitle)
                            .focused($fieldFocused)
                            .submitLabel(.done)
                            .onSubmit(addItem)
                        Button(action: addItem) {
                            Image(systemName: "plus.circle.fill")
                                .font(.title2)
                        }
                        .disabled(newTitle.trimmingCharacters(in: .whitespaces).isEmpty)
                    }
                }

                Section {
                    if store.items.isEmpty {
                        Text("Nothing to do. Enjoy your day!")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(store.items) { item in
                        Button {
                            withAnimation { store.toggle(item) }
                        } label: {
                            HStack(spacing: 12) {
                                Image(systemName: item.isDone ? "checkmark.circle.fill" : "circle")
                                    .font(.title3)
                                    .foregroundStyle(item.isDone ? Color.green : Color.secondary)
                                Text(item.title)
                                    .strikethrough(item.isDone)
                                    .foregroundStyle(item.isDone ? .secondary : .primary)
                            }
                        }
                    }
                    .onDelete(perform: store.delete)
                    .onMove(perform: store.move)
                } header: {
                    if !store.items.isEmpty {
                        Text("\(remaining) remaining")
                    }
                }
            }
            .navigationTitle("To-Do")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if store.items.contains(where: { $0.isDone }) {
                        Button("Clear Done") {
                            withAnimation { store.clearCompleted() }
                        }
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                }
            }
        }
    }

    private func addItem() {
        withAnimation { store.add(newTitle) }
        newTitle = ""
        fieldFocused = true
    }
}
