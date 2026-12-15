import Core
import Foundation

public extension SupportModel {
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

public extension SupportModel.Output {
    var message: ContactMessage? {
        let fields = state.fields
        let text = fields.text.trimmingCharacters(in: .whitespacesAndNewlines)
        let email = fields.email.trimmingCharacters(in: .whitespaces)

        guard let topic = fields.topic,
              !topic.needsText || !text.isEmpty,
              fields.text.count <= ContactMessage.maxLength,
              email.isEmpty || ContactMessage.isEmail(email) else {
            return nil
        }

        return .support(
            topic: topic,
            since: fields.since,
            text: text,
            email: email,
            device: input.device
        )
    }

    var canSend: Bool {
        message != nil && !state.task.isRunning && state.outcome.value == nil
    }

    var isChanged: Bool {
        let fields = state.fields

        return state.outcome.value == nil
            && (fields.topic != nil || !fields.text.isEmpty || !fields.email.isEmpty)
    }

    var count: Int {
        state.fields.text.count
    }

    var isOverLimit: Bool {
        count > ContactMessage.maxLength
    }

    var isEmailInvalid: Bool {
        let email = state.fields.email.trimmingCharacters(in: .whitespaces)
        return !email.isEmpty && !ContactMessage.isEmail(email)
    }

    var sentNote: String {
        if state.outcome.value?.email.isEmpty == false {
            "お問い合わせありがとうございます。\n内容を確かめて、メールでお返事します。"
        } else {
            "お知らせありがとうございます。\n内容を確かめて、直す時に役立てます。"
        }
    }
}
