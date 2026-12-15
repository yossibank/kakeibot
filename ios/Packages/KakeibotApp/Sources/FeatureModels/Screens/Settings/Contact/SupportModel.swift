import Core
import Observation

@MainActor
@Observable
public final class SupportModel: ScreenPerforming {
    public let state: State
    public let input: Input
    public let output: Output

    let dependencies: Dependencies

    public init(
        parts: ScreenParts,
        sender: ContactSender,
        device: ContactDevice = .current
    ) {
        let state = State(wait: parts.wait)
        let input = Input(device: device)

        self.state = state
        self.input = input
        self.output = Output(input: input, state: state)
        self.dependencies = Dependencies(sender: sender)
    }
}

extension SupportModel {
    struct Dependencies {
        let sender: ContactSender
    }
}

public extension SupportModel {
    func choose(_ topic: SupportTopic) {
        state.fields.topic = topic

        if !topic.asksSince {
            state.fields.since = nil
        }
    }

    func choose(_ since: SupportSince) {
        state.fields.since = state.fields.since == since ? nil : since
    }

    func send() async {
        guard output.canSend,
              let message = output.message else {
            return
        }

        if await dependencies.sender.deliver(
            message,
            task: state.task,
            notice: state.notices.error
        ) {
            state.outcome.send(message)
        }
    }
}
