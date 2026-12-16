import Core
import Foundation

public extension FeedbackModel {
    @MainActor
    final class Output {
        let input: Input
        let state: State

        init(
            input: Input,
            state: State
        ) {
            self.input = input
            self.state = state
        }
    }
}

public extension FeedbackModel.Output {
    var message: ContactMessage? {
        let fields = state.fields
        let text = fields.text.trimmingCharacters(in: .whitespacesAndNewlines)
        let email = fields.email.trimmingCharacters(in: .whitespaces)

        guard let topic = fields.topic,
              !text.isEmpty,
              fields.text.count <= ContactMessage.maxLength,
              !fields.wantsReply || ContactMessage.isEmail(email) else {
            return nil
        }

        return .feedback(
            topic: topic,
            areas: fields.areas,
            text: text,
            email: fields.wantsReply ? email : "",
            device: input.device
        )
    }

    var canSend: Bool {
        message != nil && !state.task.isRunning && state.outcome.value == nil
    }

    var isChanged: Bool {
        let fields = state.fields

        return state.outcome.value == nil
            &&
            (fields.topic != nil || !fields.areas.isEmpty || !fields.text.isEmpty || !fields
                .email.isEmpty)
    }

    var isEmailInvalid: Bool {
        let email = state.fields.email.trimmingCharacters(in: .whitespaces)
        return state.fields.wantsReply && !email.isEmpty && !ContactMessage.isEmail(email)
    }

    var count: Int {
        state.fields.text.count
    }

    var isOverLimit: Bool {
        count > ContactMessage.maxLength
    }

    var sentNote: String {
        if state.outcome.value?.email.isEmpty == false {
            "ご意見をお寄せいただき、ありがとうございます。\nご入力のメールアドレスに返信します。"
        } else {
            "ご意見をお寄せいただき、ありがとうございます。\n今後の改善に役立てます。"
        }
    }

    var sendHint: String? {
        let fields = state.fields
        let email = fields.email.trimmingCharacters(in: .whitespaces)
        let text = fields.text.trimmingCharacters(in: .whitespacesAndNewlines)

        return if canSend || state.task.isRunning || fields.topic == nil {
            nil
        } else if text.isEmpty {
            ContactHint.text
        } else if isOverLimit {
            ContactHint.overLimit
        } else if email.isEmpty {
            ContactHint.email
        } else {
            ContactHint.invalidEmail
        }
    }

    var progress: Int {
        let fields = state.fields
        let text = fields.text.trimmingCharacters(in: .whitespacesAndNewlines)
        let steps = [fields.topic != nil, !text.isEmpty, message != nil]
        return steps.filter(\.self).count
    }
}
