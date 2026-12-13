import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var store: TodoStore
    @State private var newTitle = ""
    @State private var addSpin = 0.0
    @State private var shakes: CGFloat = 0
    @State private var rainTrigger = 0
    @FocusState private var fieldFocused: Bool

    private var remaining: Int { store.items.filter { !$0.isDone }.count }
    private var progress: Double {
        store.items.isEmpty ? 0 : Double(store.items.count - remaining) / Double(store.items.count)
    }
    private var canAdd: Bool { !newTitle.trimmingCharacters(in: .whitespaces).isEmpty }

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
                                .rotationEffect(.degrees(addSpin))
                                .scaleEffect(canAdd ? 1.1 : 1)
                                .animation(.spring(response: 0.3, dampingFraction: 0.5), value: canAdd)
                        }
                        .buttonStyle(.borderless)
                        .disabled(!canAdd)
                    }
                    .modifier(Shake(animatableData: shakes))
                }

                if !store.items.isEmpty && remaining == 0 {
                    Section {
                        AllDoneBanner()
                    }
                }

                Section {
                    if store.items.isEmpty {
                        EmptyState()
                    }
                    ForEach(store.items) { item in
                        TaskRow(item: item) { toggle(item) }
                    }
                    .onDelete { offsets in
                        Haptics.impact(.rigid)
                        withAnimation { store.delete(at: offsets) }
                    }
                    .onMove(perform: store.move)
                } header: {
                    if !store.items.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("\(remaining) remaining")
                                    .contentTransition(.numericText())
                                Spacer()
                                Text("\(Int((progress * 100).rounded()))%")
                                    .contentTransition(.numericText())
                            }
                            ProgressBar(value: progress)
                        }
                        .textCase(nil)
                        .padding(.bottom, 4)
                    }
                }
            }
            .navigationTitle("To-Do")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if store.items.contains(where: { $0.isDone }) {
                        Button("Clear Done") {
                            Haptics.impact(.medium)
                            withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) {
                                store.clearCompleted()
                            }
                        }
                        .transition(.opacity.combined(with: .scale))
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    EditButton()
                }
            }
        }
        .overlay(ConfettiRain(trigger: rainTrigger))
    }

    private func toggle(_ item: TodoItem) {
        let completing = !item.isDone
        withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
            store.toggle(item)
        }
        if completing && remaining == 0 {
            Haptics.success()
            rainTrigger += 1
        }
    }

    private func addItem() {
        guard canAdd else {
            Haptics.error()
            withAnimation(.linear(duration: 0.4)) { shakes += 1 }
            return
        }
        Haptics.impact(.light)
        withAnimation(.spring(response: 0.45, dampingFraction: 0.7)) {
            store.add(newTitle)
            addSpin += 90
        }
        newTitle = ""
        fieldFocused = true
    }
}
