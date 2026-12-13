import SwiftUI
import UIKit

// MARK: - Haptics

enum Haptics {
    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle) {
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }
    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }
    static func error() {
        UINotificationFeedbackGenerator().notificationOccurred(.error)
    }
}

// MARK: - Shake (used when you try to add an empty task)

struct Shake: GeometryEffect {
    var travel: CGFloat = 8
    var shakes: CGFloat = 3
    var animatableData: CGFloat

    func effectValue(size: CGSize) -> ProjectionTransform {
        ProjectionTransform(CGAffineTransform(
            translationX: travel * sin(animatableData * .pi * shakes * 2), y: 0))
    }
}

// MARK: - Small confetti pop around a checkbox

struct ConfettiBurst: View {
    let trigger: Int
    @State private var progress: CGFloat = 0
    @State private var visible = false

    private let colors: [Color] = [.red, .orange, .yellow, .green, .blue, .purple, .pink]
    private let count = 12

    var body: some View {
        ZStack {
            ForEach(0..<count, id: \.self) { i in
                let angle = Double(i) / Double(count) * 2 * .pi
                Circle()
                    .fill(colors[i % colors.count])
                    .frame(width: 6, height: 6)
                    .scaleEffect(1.2 - progress * 0.8)
                    .offset(x: CGFloat(cos(angle)) * 30 * progress,
                            y: CGFloat(sin(angle)) * 30 * progress)
                    .opacity(Double(1 - progress))
            }
        }
        .opacity(visible ? 1 : 0)
        .allowsHitTesting(false)
        .onChange(of: trigger) { _ in
            visible = true
            withAnimation(.easeOut(duration: 0.55)) { progress = 1 }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
                visible = false
                progress = 0
            }
        }
    }
}

// MARK: - Full-screen confetti rain (when every task is done)

struct ConfettiRain: View {
    let trigger: Int

    private struct Piece: Identifiable {
        let id = UUID()
        let x: CGFloat
        let color: Color
        let size: CGFloat
        let delay: Double
        let duration: Double
        let spin: Double
        let drift: CGFloat
    }

    @State private var pieces: [Piece] = []
    @State private var falling = false

    private let colors: [Color] = [.red, .orange, .yellow, .green, .mint, .blue, .purple, .pink]

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(pieces) { p in
                    RoundedRectangle(cornerRadius: 2)
                        .fill(p.color)
                        .frame(width: p.size, height: p.size * 1.6)
                        .rotationEffect(.degrees(falling ? p.spin : 0))
                        .rotation3DEffect(.degrees(falling ? p.spin * 2 : 0), axis: (x: 1, y: 0, z: 0))
                        .position(x: p.x * geo.size.width + (falling ? p.drift : 0),
                                  y: falling ? geo.size.height + 40 : -40)
                        .animation(.easeIn(duration: p.duration).delay(p.delay), value: falling)
                }
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
        .onChange(of: trigger) { _ in
            falling = false
            pieces = (0..<90).map { _ in
                Piece(x: .random(in: 0...1),
                      color: colors.randomElement()!,
                      size: .random(in: 6...11),
                      delay: .random(in: 0...0.8),
                      duration: .random(in: 1.6...2.6),
                      spin: .random(in: -720...720),
                      drift: .random(in: -80...80))
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { falling = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.6) {
                pieces = []
                falling = false
            }
        }
    }
}

// MARK: - Floating empty-state illustration

struct EmptyState: View {
    @State private var floating = false

    var body: some View {
        VStack(spacing: 10) {
            Image(systemName: "checklist")
                .font(.system(size: 46))
                .foregroundStyle(.tint)
                .offset(y: floating ? -6 : 6)
            Text("Nothing to do. Enjoy your day!")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                floating = true
            }
        }
    }
}

// MARK: - "All done" banner

struct AllDoneBanner: View {
    @State private var appeared = false
    @State private var wiggle = false

    var body: some View {
        HStack(spacing: 10) {
            Text("🎉")
                .font(.largeTitle)
                .rotationEffect(.degrees(wiggle ? 12 : -12))
            VStack(alignment: .leading, spacing: 2) {
                Text("All done!").font(.headline)
                Text("Every task is checked off.").font(.subheadline).foregroundStyle(.secondary)
            }
        }
        .scaleEffect(appeared ? 1 : 0.4)
        .opacity(appeared ? 1 : 0)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.55)) { appeared = true }
            withAnimation(.easeInOut(duration: 0.5).repeatForever(autoreverses: true)) { wiggle = true }
        }
    }
}

// MARK: - Animated progress bar

struct ProgressBar: View {
    let value: Double   // 0...1

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(Color.secondary.opacity(0.2))
                Capsule()
                    .fill(LinearGradient(colors: [.blue, .green],
                                         startPoint: .leading, endPoint: .trailing))
                    .frame(width: max(0, geo.size.width * value))
            }
        }
        .frame(height: 6)
    }
}
