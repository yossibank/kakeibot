import Core
import FeatureModels
import Foundation
import Store
import Synchronization
import Testing

@MainActor
struct FeedbackModelTests {
    @Test
    func waitsForTopicAndText() throws {
        let model = try Self.model()

        let empty = model.output.canSend
        model.state.fields.text = "比べたい"
        let withoutTopic = model.output.canSend
        model.choose(.wish)

        #expect(!empty)
        #expect(!withoutTopic)
        #expect(model.output.canSend)
    }

    @Test
    func needsEmailOnlyWhenReplyIsWanted() throws {
        let model = try Self.model()
        model.choose(.wish)
        model.state.fields.text = "比べたい"
        model.state.fields.email = "壊れた"

        let withoutReply = model.output.canSend
        model.state.fields.wantsReply = true
        let badEmail = model.output.canSend
        let markedInvalid = model.output.isEmailInvalid
        model.state.fields.email = "a@b.jp"

        #expect(withoutReply)
        #expect(model.output.message?.email == "a@b.jp")
        #expect(!badEmail)
        #expect(markedInvalid)
        #expect(!model.output.isEmailInvalid)
        #expect(model.output.canSend)
    }

    @Test
    func hintsWhatIsMissingAndCountsProgress() throws {
        let model = try Self.model()

        let beforeTopic = model.output.sendHint
        let emptyProgress = model.output.progress
        model.choose(.wish)
        let withoutText = model.output.sendHint
        model.state.fields.text = "比べたい"
        model.state.fields.wantsReply = true
        let withoutEmail = model.output.sendHint
        let writtenProgress = model.output.progress
        model.state.fields.email = "壊れた"
        let badEmail = model.output.sendHint
        model.state.fields.email = "a@b.jp"

        #expect(beforeTopic == nil)
        #expect(emptyProgress == 0)
        #expect(withoutText == "内容を書くと送信できます")
        #expect(withoutEmail == "メールアドレスを入力すると送信できます")
        #expect(writtenProgress == 2)
        #expect(badEmail == "メールアドレスを直すと送信できます")
        #expect(model.output.sendHint == nil)
        #expect(model.output.progress == 3)
    }

    @Test
    func refusesTextOverLimit() throws {
        let model = try Self.model()
        model.choose(.other)
        model.state.fields.text = String(repeating: "あ", count: ContactMessage.maxLength + 1)

        #expect(model.output.isOverLimit)
        #expect(!model.output.canSend)
    }

    @Test
    func togglesAreasAndInsertsStarters() throws {
        let model = try Self.model()

        model.toggle(.home)
        model.toggle(.review)
        model.toggle(.home)
        model.insert("できたらうれしい")
        model.insert("で使いたい")

        #expect(model.state.fields.areas == [.review])
        #expect(model.state.fields.text == "できたらうれしい\nで使いたい")
    }

    @Test
    func reportsChangeUntilSent() async throws {
        let model = try Self.model()

        let opened = model.output.isChanged
        model.toggle(.home)
        let picked = model.output.isChanged
        model.choose(.wish)
        model.state.fields.text = "比べたい"
        await model.send()

        #expect(!opened)
        #expect(picked)
        #expect(!model.output.isChanged)
    }

    @Test
    func sendsOnceAndReportsOutcome() async throws {
        let sent = Mutex<[ContactMessage]>([])
        let model = try Self.model(sender: ContactSender { message in
            sent.withLock { $0.append(message) }
        })
        model.choose(.wish)
        model.toggle(.review)
        model.state.fields.text = "比べたい"

        await model.send()
        await model.send()

        #expect(sent.withLock { $0.count } == 1)
        #expect(model.state.outcome.value?.body == "【ほしい機能】\n画面：振り返り\n\n比べたい")
        #expect(model.state.outcome.value?.device == Self.device)
        #expect(!model.output.canSend)
    }

    @Test
    func keepsInputWhenSendingFails() async throws {
        let model = try Self.model(sender: .unavailable)
        model.choose(.wish)
        model.state.fields.text = "比べたい"

        await model.send()

        #expect(model.state.outcome.value == nil)
        #expect(model.state.notices.error.message != nil)
        #expect(model.state.fields.text == "比べたい")
        #expect(model.output.canSend)
    }
}

private extension FeedbackModelTests {
    static let device = ContactDevice(model: "iPhone 17", system: "26.2", app: "1.12.0")

    static func model(sender: ContactSender = ContactSender { _ in }) throws -> FeedbackModel {
        let parts = try ScreenParts(
            database: AppDatabase.inMemory(),
            clock: .fixed(Date(timeIntervalSince1970: 1_791_000_000))
        )

        return FeedbackModel(parts: parts, sender: sender, device: device)
    }
}
