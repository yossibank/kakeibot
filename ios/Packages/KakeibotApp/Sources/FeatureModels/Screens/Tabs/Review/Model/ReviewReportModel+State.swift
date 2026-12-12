import Observation

extension ReviewReportModel {
    struct CommentRequests: Equatable {
        private(set) var keys: Set<String> = []
    }

    @MainActor
    @Observable
    final class State {
        var reasonRequests = CommentRequests()
        var noteRequests = CommentRequests()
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
