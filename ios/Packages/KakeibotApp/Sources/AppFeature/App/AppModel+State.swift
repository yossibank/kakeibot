import Core
import DesignSystem
import FeatureModels
import Observation
import Store
import Sync

extension AppModel {
    struct ObservationStop: Equatable {
        private(set) var isStopped = false
    }

    struct Reveal: Equatable {
        private(set) var curtain: Curtain = .covering
        private(set) var hasSwept = false
        private(set) var isHomeLoaded = false
    }

    enum Launch {
        case opening
        case onboarding(Opened)
        case ready(Opened)
        case failed
    }

    struct Opened {
        let database: AppDatabase
        let parts: ScreenParts
    }

    enum Curtain {
        case covering
        case leaving
        case finished
    }

    @MainActor
    struct Notices: ScreenNotices {
        let error: ErrorNotice

        init(wait: ScreenWait) {
            self.error = ErrorNotice(wait: wait)
        }
    }

    @MainActor
    @Observable
    final class State {
        let notices: Notices

        internal(set) var launch: Launch = .opening
        internal(set) var reveal = Reveal()

        let observation = ObservationRound()

        @ObservationIgnored internal(set) var foreground = ForegroundReturn()
        @ObservationIgnored internal(set) var stop = ObservationStop()

        init(wait: ScreenWait) {
            self.notices = Notices(wait: wait)
        }
    }
}

extension AppModel.ObservationStop {
    mutating func stop() {
        isStopped = true
    }

    mutating func resume() -> Bool {
        guard isStopped else {
            return false
        }

        isStopped = false

        return true
    }
}

extension AppModel.Reveal {
    mutating func finishSweep() {
        hasSwept = true
    }

    mutating func leaveCurtain() {
        curtain = .leaving
    }

    mutating func finishCurtain() {
        curtain = .finished
    }

    mutating func markHomeLoaded() {
        isHomeLoaded = true
    }
}

extension AppModel.Curtain {
    var isShown: Bool {
        self != .finished
    }

    var isRevealed: Bool {
        self != .covering
    }
}

extension AppModel.Launch {
    var database: AppDatabase? {
        switch self {
        case let .onboarding(opened), let .ready(opened): opened.database
        case .opening, .failed: nil
        }
    }
}
