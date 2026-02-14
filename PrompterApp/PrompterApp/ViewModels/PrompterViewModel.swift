import Foundation
import Combine

class PrompterViewModel: ObservableObject {
    @Published var elapsedSeconds: Int = 0
    @Published var state: TimerState = .stopped
    @Published var scrollSpeed: Double = 2.0  // pixels per tick (0.05s interval)
    @Published var fontSize: CGFloat = 36

    enum TimerState { case stopped, running, paused }

    private var timerCancellable: AnyCancellable?
    private var startDate: Date?
    private var accumulatedTime: TimeInterval = 0

    var isRunning: Bool { state == .running }

    var timeString: String {
        let m = elapsedSeconds / 60
        let s = elapsedSeconds % 60
        return String(format: "%02d:%02d", m, s)
    }

    func toggle() {
        switch state {
        case .stopped, .paused: resume()
        case .running: pause()
        }
    }

    func stop() {
        timerCancellable?.cancel()
        timerCancellable = nil
        startDate = nil
        accumulatedTime = 0
        elapsedSeconds = 0
        state = .stopped
    }

    private func resume() {
        state = .running
        startDate = Date()
        timerCancellable = Timer.publish(every: 0.5, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self, let start = self.startDate else { return }
                self.elapsedSeconds = Int(self.accumulatedTime + Date().timeIntervalSince(start))
            }
    }

    private func pause() {
        state = .paused
        if let start = startDate {
            accumulatedTime += Date().timeIntervalSince(start)
        }
        startDate = nil
        timerCancellable?.cancel()
        timerCancellable = nil
    }
}
