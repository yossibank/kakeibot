import Core
import Foundation
import Observation

@MainActor
@Observable
public final class EntryVoiceFlow: ScreenPerforming {
    public let state: State
    public let input: Input
    public let output: Output

    let dependencies: Dependencies
    let runtime = Runtime()

    init(dependencies: Dependencies) {
        let state = State(wait: dependencies.wait)
        let input = Input(silenceDuration: dependencies.silence / .seconds(1))

        self.state = state
        self.input = input
        self.output = Output(input: input, state: state)
        self.dependencies = dependencies
    }
}

extension EntryVoiceFlow {
    @MainActor
    final class Runtime {
        var source: (any EntryVoiceSource)?
        var session: Session?
        var lastVoice: Date?
        var silenceTask: Task<Void, Never>?
    }

    struct Dependencies {
        var isAvailable: () async -> Bool
        var isDenied: () -> Bool
        var requestPermission: () async -> Bool
        var makeSource: @MainActor () -> (any EntryVoiceSource)?
        var prepare: @MainActor () -> Void
        var choose: @MainActor (EntryVoiceQuestion) async -> VoiceReading.Choice?
        var clock: ScreenClock
        var wait: ScreenWait
        var sleep: @Sendable (Duration) async throws -> Void
        var silence: Duration
    }
}

public extension EntryVoiceFlow {
    internal static let failedMessage = "声を聞き取れませんでした。もう一度押してください"

    static let levelCount = 16

    internal static let quietLevels = [Double](repeating: 0, count: levelCount)

    func checkAvailability() async {
        input.isAvailable = await dependencies.isAvailable()
    }

    func start(
        for model: EntryModel,
        today: LocalDate,
        onApplied: @escaping @MainActor () -> Void
    ) async {
        guard state.presented.step == nil, !state.task.isRunning else {
            return
        }

        await state.task.attempt {
            await begin(for: model, today: today, onApplied: onApplied)
        }
    }

    func finish() async {
        guard state.presented.step == .listening, let source = runtime.source,
              let session = runtime.session else {
            return
        }

        runtime.silenceTask?.cancel()
        input.levels = Self.quietLevels
        state.silence.clear()
        state.presented.step = .reading
        state.rounds.end()
        await source.finish()
        await read(input.transcript, in: session)
        reset()
    }

    func cancel() async {
        guard let source = runtime.source else {
            reset()
            return
        }

        runtime.silenceTask?.cancel()
        countEnd()
        await source.cancel()
        reset()
    }

    func undoLast(in model: EntryModel) {
        if let undo = state.notices.result.take()?.undo {
            model.undo(undo)
        }
    }

    func clearNotice() {
        state.notices.result.dismiss()
    }

    func closeDenied() {
        if state.presented.step == .denied {
            state.presented.step = nil
        }
    }

    private func begin(
        for model: EntryModel,
        today: LocalDate,
        onApplied: @escaping @MainActor () -> Void
    ) async {
        clearNotice()

        guard await dependencies.requestPermission() else {
            setDenied(dependencies.isDenied())
            return
        }

        guard let source = dependencies.makeSource() else {
            return
        }

        runtime.source = source
        runtime.session = Session(model: model, today: today, onApplied: onApplied)
        input.transcript = EntryVoiceTranscript()
        input.preview = nil
        startListening()

        do {
            try await source.start(hints: model.output.voiceHints) { [weak self] event in
                self?.receive(event)
            }
        } catch {
            await source.cancel()

            guard runtime.source === source else {
                return
            }

            reset()
            countEnd()
            model.state.errorNotice.show(Self.failedMessage)

            return
        }

        guard runtime.source === source, state.presented.step == .listening else {
            await source.cancel()
            return
        }

        dependencies.prepare()
    }
}

extension EntryVoiceFlow {
    func setDenied(_ isDenied: Bool) {
        state.presented.step = isDenied ? .denied : nil
    }

    func startListening() {
        state.presented.step = .listening
        state.rounds.start()
    }

    func startSilence(at date: Date) {
        state.silence.start(at: date)
    }

    func clearSilence() {
        state.silence.clear()
    }

    func countEnd() {
        state.rounds.end()
    }
}

private extension EntryVoiceFlow {
    static let voiceLevel = 0.2

    func receive(_ event: EntryVoiceEvent) {
        if state.presented.step == .reading, case let .transcript(transcript) = event {
            input.transcript = transcript
            return
        }

        guard state.presented.step == .listening else {
            return
        }

        switch event {
        case let .transcript(transcript):
            input.transcript = transcript

            if let session = runtime.session {
                input.preview = session.model.output.voiceReading(
                    from: transcript.text,
                    today: session.today,
                    choice: nil
                )
            }

            if !transcript.isEmpty, runtime.lastVoice == nil {
                waitForSilence()
            }

        case let .level(level):
            input.levels = [level] + input.levels.dropLast()
            follow(level)
        }
    }

    func follow(_ level: Double) {
        guard level < Self.voiceLevel else {
            runtime.lastVoice = dependencies.clock.now
            runtime.silenceTask?.cancel()
            runtime.silenceTask = nil
            clearSilence()

            return
        }

        if runtime.lastVoice != nil {
            waitForSilence()
        }
    }

    func waitForSilence() {
        guard runtime.silenceTask == nil else {
            return
        }

        let silence = dependencies.silence
        let sleep = dependencies.sleep

        startSilence(at: dependencies.clock.now)

        runtime.silenceTask = Task { [weak self] in
            try? await sleep(silence)

            guard !Task.isCancelled else {
                return
            }

            await self?.finish()
        }
    }

    func reset() {
        runtime.silenceTask?.cancel()
        runtime.silenceTask = nil
        runtime.lastVoice = nil
        input.levels = Self.quietLevels
        runtime.source = nil
        runtime.session = nil
        state.silence.clear()
        state.presented.step = nil
        input.preview = nil
    }
}

extension EntryVoiceFlow.Dependencies {
    static func live(
        clock: ScreenClock,
        wait: ScreenWait
    ) -> EntryVoiceFlow.Dependencies {
        EntryVoiceFlow.Dependencies(
            isAvailable: EntryVoiceReader.isAvailable,
            isDenied: EntryVoiceReader.isDenied,
            requestPermission: EntryVoiceReader.requestPermission,
            makeSource: EntryVoiceReader.makeSource,
            prepare: EntryVoiceReader.prepare,
            choose: EntryVoiceReader.choose,
            clock: clock,
            wait: wait,
            sleep: { duration in
                try await Task.sleep(for: duration)
            },
            silence: .seconds(1)
        )
    }
}
