import Core
import Foundation
import Observation

extension EntryVoiceFlow {
    static func spokenText(
        of transcript: EntryVoiceTranscript,
        in session: Session
    ) -> String {
        let primary = transcript.text.trimmingCharacters(in: .whitespacesAndNewlines)
        let candidates = [primary] + transcript.alternatives

        let withAmount = candidates.first { candidate in
            session.model.output.voiceReading(from: candidate, today: session.today, choice: nil)
                .amount != nil
        }

        return withAmount ?? primary
    }

    func read(
        _ transcript: EntryVoiceTranscript,
        in session: Session
    ) async {
        let model = session.model
        let text = Self.spokenText(of: transcript, in: session)

        guard !text.isEmpty else {
            state.notices.result.show(Notice(outcome: .unheard, count: 0, text: "", undo: nil))
            return
        }

        let question = EntryVoiceQuestion(
            text: text,
            categories: model.output.categories.map(\.name),
            wallets: model.output.payment.wallets.map(\.name),
            examples: model.output.voiceExamples(for: text)
        )

        let choice = await dependencies.choose(question)
        let reading = model.output.voiceReading(from: text, today: session.today, choice: choice)

        guard !reading.isEmpty else {
            state.notices.result.show(Notice(outcome: .unheard, count: 0, text: text, undo: nil))
            return
        }

        let undo = model.apply(reading)

        guard reading.amount != nil else {
            state.notices.result.show(
                Notice(outcome: .missingAmount, count: reading.count, text: text, undo: nil)
            )

            return
        }

        state.notices.result.show(
            Notice(outcome: .applied, count: reading.count, text: text, undo: undo)
        )

        session.onApplied()
    }
}
