import Observation

@MainActor
@Observable
public final class TimedNotice<Value: Equatable> {
    public private(set) var current: Value?

    @ObservationIgnored private var count = 0
    @ObservationIgnored private var timer: Task<Void, Never>?

    @ObservationIgnored private let wait: ScreenWait
    @ObservationIgnored private let duration: Duration

    public init(
        wait: ScreenWait,
        duration: Duration
    ) {
        self.wait = wait
        self.duration = duration
    }
}

public extension TimedNotice {
    func show(_ value: Value) {
        count += 1

        let id = count

        current = value
        timer?.cancel()

        timer = wait.after(duration) { [weak self] in
            guard let self, count == id else {
                return
            }

            current = nil
        }
    }

    func clear() {
        timer?.cancel()
        timer = nil
        current = nil
    }

    func isShowing(_ value: Value) -> Bool {
        current == value
    }
}
