import SwiftUI

struct TaskRow: View {
    let item: TodoItem
    let onToggle: () -> Void

    @State private var pop = false
    @State private var burst = 0

    var body: some View {
        Button {
            let completing = !item.isDone
            Haptics.impact(completing ? .medium : .light)
            if completing { burst += 1 }
            onToggle()
            withAnimation(.spring(response: 0.2, dampingFraction: 0.4)) { pop = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                withAnimation(.spring(response: 0.35, dampingFraction: 0.5)) { pop = false }
            }
        } label: {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .strokeBorder(Color.secondary.opacity(0.5), lineWidth: 2)
                    Circle()
                        .fill(Color.green)
                        .scaleEffect(item.isDone ? 1 : 0.01)
                    Image(systemName: "checkmark")
                        .font(.system(size: 12, weight: .heavy))
                        .foregroundColor(.white)
                        .scaleEffect(item.isDone ? 1 : 0.01)
                        .rotationEffect(.degrees(item.isDone ? 0 : -120))
                    ConfettiBurst(trigger: burst)
                }
                .frame(width: 26, height: 26)
                .scaleEffect(pop ? 1.35 : 1)

                Text(item.title)
                    .foregroundStyle(item.isDone ? .secondary : .primary)
                    .overlay(
                        Rectangle()
                            .fill(Color.secondary)
                            .frame(height: 1.5)
                            .scaleEffect(x: item.isDone ? 1 : 0, y: 1, anchor: .leading)
                    )
                    .opacity(item.isDone ? 0.7 : 1)

                Spacer(minLength: 0)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
