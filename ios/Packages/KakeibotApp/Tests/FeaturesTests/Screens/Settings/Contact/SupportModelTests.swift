import Core
import FeatureModels
import Foundation
import Store
import Synchronization
import Testing

@MainActor
struct SupportModelTests {
    @Test
    func sendsTroubleWithoutText() throws {
        let model = try Self.model()

        let empty = model.output.canSend
        model.choose(.saving)

        #expect(!empty)
        #expect(model.output.canSend)
        #expect(model.output.message?.kind == .bug)
    }

    @Test
    func needsTextForUsage() throws {
        let model = try Self.model()
        model.choose(.usage)

        let withoutText = model.output.canSend
        model.state.fields.text = "予算を足せますか"

        #expect(!withoutText)
        #expect(model.output.message?.kind == .question)
    }

    @Test
    func togglesSinceAndClearsItForUsage() throws {
        let model = try Self.model()
        model.choose(.sync)

        model.choose(.update)
        let picked = model.state.fields.since
        model.choose(.update)
        let unpicked = model.state.fields.since
        model.choose(.today)
        model.choose(.usage)

        #expect(picked == .update)
        #expect(unpicked == nil)
        #expect(model.state.fields.since == nil)
    }

    @Test
    func refusesInvalidEmail() throws {
        let model = try Self.model()
        model.choose(.widget)
        model.state.fields.email = "kakei@"

        let invalid = model.output.canSend
        model.state.fields.email = " kakei@example.com "

        #expect(!invalid)
        #expect(model.output.canSend)
        #expect(model.output.message?.email == "kakei@example.com")
    }

    @Test
    func hintsWhatIsMissing() throws {
        let model = try Self.model()

        let beforeTopic = model.output.sendHint
        model.choose(.usage)
        let withoutText = model.output.sendHint
        model.state.fields.text = "予算を足せますか"
        model.state.fields.email = "kakei@"
        let badEmail = model.output.sendHint
        model.state.fields.email = ""

        #expect(beforeTopic == nil)
        #expect(withoutText == "内容を書くと送信できます")
        #expect(badEmail == "メールアドレスを直すと送信できます")
        #expect(model.output.sendHint == nil)
    }

    @Test
    func reportsChangeUntilSent() async throws {
        let model = try Self.model()

        let opened = model.output.isChanged
        model.choose(.widget)
        let picked = model.output.isChanged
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
        model.choose(.sync)
        model.choose(.update)

        await model.send()
        await model.send()

        #expect(sent.withLock { $0.count } == 1)
        #expect(model.state.outcome.value?.body == "【同期・共有がうまくいかない】\nいつから：アップデート後から")
    }

    @Test
    func keepsInputWhenSendingFails() async throws {
        let model = try Self.model(sender: .unavailable)
        model.choose(.amount)
        model.state.fields.text = "ずれる"

        await model.send()

        #expect(model.state.outcome.value == nil)
        #expect(model.state.notices.error.message != nil)
        #expect(model.output.canSend)
    }
}

private extension SupportModelTests {
    static func model(sender: ContactSender = ContactSender { _ in }) throws -> SupportModel {
        let parts = try ScreenParts(
            database: AppDatabase.inMemory(),
            clock: .fixed(Date(timeIntervalSince1970: 1_791_000_000))
        )

        return SupportModel(
            parts: parts,
            sender: sender,
            device: ContactDevice(model: "iPhone 17", system: "26.2", app: "1.12.0")
        )
    }
}
