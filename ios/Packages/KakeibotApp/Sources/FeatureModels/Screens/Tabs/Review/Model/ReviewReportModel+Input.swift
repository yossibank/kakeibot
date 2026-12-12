import Core
import Foundation
import Observation

public extension ReviewReportModel {
    @MainActor
    @Observable
    final class Input {
        public internal(set) var checkTime: Date
        public internal(set) var goals: [ReviewGoal] = []
        public internal(set) var seenReports: Set<String>?

        var reasons: [String: String] = [:]
        var notes: [String: String] = [:]

        init(checkTime: Date) {
            self.checkTime = checkTime
        }
    }
}
