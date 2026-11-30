import Core
import Foundation
import Observation

public extension ReviewModel {
    struct CommentRequests: Equatable, Sendable {
        public private(set) var keys: Set<String> = []

        public init() {}
    }

    struct PeriodCursor: Equatable, Sendable {
        public private(set) var offset = 0
        public private(set) var isMovingForward = true

        public init() {}
    }

    enum Sheet: Equatable, Sendable {
        case share(Share)
        case analysis
        case stamp(StampBook.Tally)
    }

    enum Opening: Equatable, Sendable {
        case entry(Entry.ID)
        case recurring(Recurring.ID)
        case day(LocalDate)
    }

    struct Presented: ScreenEditable {
        public var sheet = Shown<Sheet>()
        public var analysisShare = Shown<Share>()

        public internal(set) var pending: Opening?
    }

    @MainActor
    struct Notices: ScreenNotices {
        public let error: ErrorNotice

        init(wait: ScreenWait) {
            self.error = ErrorNotice(wait: wait)
        }
    }

    @MainActor
    @Observable
    final class State: NoticesHolding {
        public var presented = Presented()

        public let notices: Notices

        public private(set) var cursor = PeriodCursor()

        public internal(set) var reasonRequests = CommentRequests()
        public internal(set) var noteRequests = CommentRequests()

        init(wait: ScreenWait) {
            self.notices = Notices(wait: wait)
        }
    }
}

public extension ReviewModel.CommentRequests {
    mutating func begin(_ key: String) -> Bool {
        keys.insert(key).inserted
    }

    mutating func cancel(_ key: String) {
        keys.remove(key)
    }
}

public extension ReviewModel.PeriodCursor {
    var isCurrent: Bool {
        offset == 0
    }

    func canMove(by count: Int) -> Bool {
        offset + count <= 0
    }

    mutating func move(by count: Int) {
        guard canMove(by: count) else {
            return
        }

        isMovingForward = count > 0
        offset += count
    }

    mutating func moveToCurrent() {
        isMovingForward = true
        offset = 0
    }

    mutating func restart(movingForward isMovingForward: Bool) {
        self.isMovingForward = isMovingForward
        offset = 0
    }
}

public extension ReviewModel.Sheet {
    enum Key: Hashable {
        case share(ReviewModel.Share.Key)
        case analysis
        case stamp(Icon.ID)
    }
}

extension ReviewModel.State {
    func open(afterSheet opening: ReviewModel.Opening) {
        presented.pending = opening
        presented.analysisShare.closeAll()
        presented.sheet.closeAll()
    }

    func takePending() -> ReviewModel.Opening? {
        guard let pending = presented.pending else {
            return nil
        }

        presented.pending = nil

        return pending
    }

    func restart(movingForward isMovingForward: Bool) {
        cursor.restart(movingForward: isMovingForward)
    }

    func move(by count: Int) {
        guard cursor.canMove(by: count) else {
            return
        }

        cursor.move(by: count)
    }

    func moveToCurrent() {
        guard cursor.offset < 0 else {
            return
        }

        cursor.moveToCurrent()
    }
}

extension ReviewModel.Sheet: Identifiable {
    public var id: Key {
        switch self {
        case let .share(share): .share(share.id)
        case .analysis: .analysis
        case let .stamp(tally): .stamp(tally.id)
        }
    }
}
