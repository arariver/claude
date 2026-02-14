import SwiftUI

// Measures the height of the scrolling text content
private struct TextHeightKey: PreferenceKey {
    static var defaultValue: CGFloat = 0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

struct PrompterView: View {
    let script: Script
    @StateObject private var vm = PrompterViewModel()
    @Environment(\.dismiss) private var dismiss

    // Scroll state
    @State private var scrollOffset: CGFloat = 0
    @State private var textHeight: CGFloat = 0
    @State private var containerHeight: CGFloat = UIScreen.main.bounds.height
    @State private var dragStartOffset: CGFloat = 0
    @State private var isDragging: Bool = false

    // Auto-scroll fires 20 times/sec; scrollOffset += scrollSpeed pixels each tick
    private let scrollTimer = Timer.publish(every: 0.05, on: .main, in: .common).autoconnect()

    private var isOverTime: Bool {
        vm.elapsedSeconds >= script.targetMinutes * 60
    }

    private var timeColor: Color {
        isOverTime ? .red : .white
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            // ── Scrolling text area ──────────────────────────────────────
            GeometryReader { geo in
                VStack(alignment: .leading, spacing: 0) {
                    // Initial top padding so first line starts at center
                    Color.clear.frame(height: geo.size.height * 0.4)

                    Group {
                        if script.content.isEmpty {
                            Text("（原稿が空です）\n\n編集画面で内容を入力してください。")
                                .foregroundStyle(.white.opacity(0.35))
                        } else {
                            Text(script.content)
                                .foregroundStyle(.white)
                        }
                    }
                    .font(.system(size: vm.fontSize, weight: .regular))
                    .lineSpacing(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 28)
                    .background(
                        GeometryReader { p in
                            Color.clear.preference(key: TextHeightKey.self, value: p.size.height)
                        }
                    )

                    // Bottom padding so text can fully scroll off screen
                    Color.clear.frame(height: geo.size.height * 0.6)
                }
                .offset(y: -scrollOffset)
                .onAppear { containerHeight = geo.size.height }
            }
            .clipped()
            .gesture(
                DragGesture(minimumDistance: 5)
                    .onChanged { value in
                        if !isDragging {
                            isDragging = true
                            dragStartOffset = scrollOffset
                        }
                        // Drag up → positive translation.height → increase scrollOffset
                        let proposed = dragStartOffset - value.translation.height
                        scrollOffset = max(0, proposed)
                    }
                    .onEnded { _ in isDragging = false }
            )

            // ── Controls overlay ─────────────────────────────────────────
            VStack(spacing: 0) {
                topBar
                Spacer()
                bottomControls
            }
        }
        .onReceive(scrollTimer) { _ in
            guard vm.isRunning && !isDragging else { return }
            scrollOffset += CGFloat(vm.scrollSpeed)
        }
        .onPreferenceChange(TextHeightKey.self) { textHeight = $0 }
        .statusBarHidden(true)
        .preferredColorScheme(.dark)
    }

    // ── Top bar: dismiss + timer ──────────────────────────────────────────
    private var topBar: some View {
        HStack(alignment: .center) {
            Button { dismiss() } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(.white.opacity(0.6))
            }

            Spacer()

            VStack(spacing: 2) {
                Text(vm.timeString)
                    .font(.system(size: 30, weight: .bold, design: .monospaced))
                    .foregroundStyle(timeColor)
                    .animation(.easeInOut(duration: 0.3), value: isOverTime)

                HStack(spacing: 4) {
                    Image(systemName: "flag.checkered")
                        .font(.caption2)
                    Text("目標 \(script.targetMinutes)分")
                        .font(.caption)
                }
                .foregroundStyle(isOverTime ? .red.opacity(0.7) : .white.opacity(0.45))
            }

            Spacer()

            // Symmetry placeholder
            Color.clear.frame(width: 30, height: 30)
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
        .padding(.bottom, 16)
        .background(
            LinearGradient(
                colors: [.black.opacity(0.85), .clear],
                startPoint: .top, endPoint: .bottom
            )
        )
    }

    // ── Bottom controls: speed + playback ────────────────────────────────
    private var bottomControls: some View {
        VStack(spacing: 18) {
            // Scroll speed slider
            HStack(spacing: 10) {
                Image(systemName: "tortoise.fill")
                    .foregroundStyle(.white.opacity(0.55))
                Slider(value: $vm.scrollSpeed, in: 0.5...6.0)
                    .tint(.white)
                Image(systemName: "hare.fill")
                    .foregroundStyle(.white.opacity(0.55))
            }
            .padding(.horizontal, 32)

            // Playback buttons
            HStack(spacing: 44) {
                // Font size cycle (28 → 36 → 44 → 28)
                Button {
                    let sizes: [CGFloat] = [28, 36, 44]
                    let next = (sizes.firstIndex(of: vm.fontSize).map { ($0 + 1) % sizes.count } ?? 1)
                    vm.fontSize = sizes[next]
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "textformat.size")
                            .font(.title2)
                        Text("\(Int(vm.fontSize))pt")
                            .font(.system(size: 10))
                    }
                    .foregroundStyle(.white.opacity(0.75))
                    .frame(width: 52)
                }

                // Play / Pause
                Button { vm.toggle() } label: {
                    ZStack {
                        Circle()
                            .fill(.white)
                            .frame(width: 72, height: 72)
                        Image(systemName: vm.isRunning ? "pause.fill" : "play.fill")
                            .font(.title)
                            .foregroundStyle(.black)
                            .offset(x: vm.isRunning ? 0 : 3)
                    }
                }

                // Stop / Reset
                Button {
                    vm.stop()
                    withAnimation(.easeOut(duration: 0.4)) {
                        scrollOffset = 0
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "stop.circle.fill")
                            .font(.title2)
                        Text("リセット")
                            .font(.system(size: 10))
                    }
                    .foregroundStyle(.red.opacity(0.8))
                    .frame(width: 52)
                }
            }
        }
        .padding(.vertical, 20)
        .padding(.horizontal, 24)
        .background(
            LinearGradient(
                colors: [.clear, .black.opacity(0.85)],
                startPoint: .top, endPoint: .bottom
            )
        )
    }
}
