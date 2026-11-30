import Core
import Foundation
import Observation

public extension EntryVoiceFlow {
    struct Rounds: Equatable, Sendable {
        public private(set) var starts = 0
        public private(set) var ends = 0

        public init() {}
    }

    struct Silence: Equatable, Sendable {
        public private(set) var startedAt: Date?

        public init() {}
    }

    struct Notice: Equatable, Identifiable {
        public let id = UUID()

        let outcome: Outcome
        let count: Int
        let text: String
        let undo: EntryModel.VoiceUndo?
    }

    @MainActor
    struct Notices {
        public let result: UndoNotice<Notice>

        init(wait: ScreenWait) {
            self.result = UndoNotice(wait: wait)
        }
    }

    struct Presented: Equatable, Sendable {
        public internal(set) var step: EntryVoiceFlow.Step?
    }

    @MainActor
    @Observable
    final class State {
        public internal(set) var presented = Presented()

        public let notices: Notices
        public let task = ModelTask()

        public private(set) var silence = Silence()
        public private(set) var rounds = Rounds()

        init(wait: ScreenWait) {
            self.notices = Notices(wait: wait)
        }
    }

    internal struct Session {
        let model: EntryModel
        let today: LocalDate
        let onApplied: @MainActor () -> Void
    }

    enum Step: Hashable, Sendable {
        case listening
        case reading
        case denied
    }

    internal enum Outcome: Equatable {
        case applied
        case missingAmount
        case unheard
    }
}

public extension EntryVoiceFlow.Rounds {
    mutating func start() {
        starts += 1
    }

    mutating func end() {
        ends += 1
    }
}

public extension EntryVoiceFlow.Silence {
    mutating func start(at date: Date) {
        startedAt = date
    }

    mutating func clear() {
        startedAt = nil
    }
}

extension EntryVoiceFlow.State {
    func setDenied(_ isDenied: Bool) {
        presented.step = isDenied ? .denied : nil
    }

    func closeDenied() {
        if presented.step == .denied {
            presented.step = nil
        }
    }

    func startListening() {
        presented.step = .listening
        rounds.start()
    }

    func startSilence(at date: Date) {
        silence.start(at: date)
    }

    func clearSilence() {
        silence.clear()
    }

    func finish() {
        silence.clear()
        presented.step = .reading
        rounds.end()
    }

    func countEnd() {
        rounds.end()
    }

    func reset() {
        silence.clear()
        presented.step = nil
    }
}

public extension EntryVoiceFlow.Notice {
    var title: String {
        switch outcome {
        case .applied: "声から \(count) つ入れました"
        case .missingAmount: "金額が聞き取れませんでした"
        case .unheard: text.isEmpty ? "聞き取れませんでした" : "入れられる項目がありませんでした"
        }
    }

    var message: String? {
        text.isEmpty ? nil : "「\(text)」"
    }

    var hint: String? {
        outcome == .applied ? nil : "もう一度「声」を押して話すか、テンキーで入れてください"
    }

    var canUndo: Bool {
        outcome == .applied
    }
}
