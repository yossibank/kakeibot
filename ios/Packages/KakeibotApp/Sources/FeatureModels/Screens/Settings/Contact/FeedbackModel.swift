import Core
import Observation

@MainActor
@Observable
public final class FeedbackModel: ScreenPerforming {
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

extension FeedbackModel {
    struct Dependencies {
        let sender: ContactSender
    }
}

public extension FeedbackModel {
    func choose(_ topic: FeedbackTopic) {
        state.fields.topic = topic
    }

    func toggle(_ area: FeedbackArea) {
        if state.fields.areas.contains(area) {
            state.fields.areas.remove(area)
        } else {
            state.fields.areas.insert(area)
        }
    }

    func insert(_ starter: String) {
        let text = state.fields.text

        state.fields.text = text.isEmpty || text.hasSuffix("\n")
            ? text + starter
            : text + "\n" + starter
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
