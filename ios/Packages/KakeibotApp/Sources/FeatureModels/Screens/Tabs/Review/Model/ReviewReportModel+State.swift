import Observation

public extension ReviewReportModel {
    internal struct CommentRequests: Equatable {
        private(set) var keys: Set<String> = []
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
        public let notices: Notices
        public let task = ModelTask()

        var reasonRequests = CommentRequests()
        var noteRequests = CommentRequests()

        init(wait: ScreenWait) {
            self.notices = Notices(wait: wait)
        }
    }
}

extension ReviewReportModel.CommentRequests {
    mutating func begin(_ key: String) -> Bool {
        keys.insert(key).inserted
    }

    mutating func cancel(_ key: String) {
        keys.remove(key)
    }
}
