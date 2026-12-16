import Core
import Foundation
import Testing

struct ContactMessageTests {
    @Test
    func writesFeedbackWithAreasInListOrder() {
        let message = ContactMessage.feedback(
            topic: .wish,
            areas: [.widget, .review],
            text: "  前の年と比べたい \n",
            email: "",
            device: Self.device
        )

        #expect(message.kind == .request)
        #expect(message.body == "【ほしい機能】\n画面：振り返り・ウィジェット\n\n前の年と比べたい")
    }

    @Test
    func writesFeedbackWithoutAreas() {
        let message = ContactMessage.feedback(
            topic: .praise,
            areas: [],
            text: "楽しい",
            email: "",
            device: Self.device
        )

        #expect(message.body == "【気に入っているところ】\n\n楽しい")
    }

    @Test
    func writesSupportWithSinceAndNoText() {
        let message = ContactMessage.support(
            topic: .sync,
            since: .update,
            text: "",
            email: "a@b.jp",
            device: Self.device
        )

        #expect(message.kind == .bug)
        #expect(message.body == "【同期・共有がうまくいかない】\nいつから：アップデート後から")
        #expect(message.email == "a@b.jp")
    }

    @Test
    func asksUsageAsQuestion() {
        #expect(SupportTopic.usage.kind == .question)
        #expect(!SupportTopic.usage.asksSince)
        #expect(SupportTopic.usage.needsText)
        #expect(SupportTopic.saving.asksSince)
        #expect(!SupportTopic.saving.needsText)
    }

    @Test(arguments: [
        ("a@b.jp", true),
        ("name.kakei@example.co.jp", true),
        ("", false),
        ("a@b", false),
        ("@b.jp", false),
        ("a@@b.jp", false),
        ("a@.jp", false),
        ("a b@c.jp", false)
    ])
    func checksEmail(text: String, isEmail: Bool) {
        #expect(ContactMessage.isEmail(text) == isEmail)
    }

    @Test
    func fillsEveryFormEntry() {
        let message = ContactMessage(
            kind: .question,
            body: "本文",
            email: "a@b.jp",
            device: Self.device
        )
        let items = Dictionary(uniqueKeysWithValues: message.formItems.map { (
            $0.name,
            $0.value ?? ""
        ) })

        #expect(items == [
            "entry.1974137174": "使い方の質問",
            "entry.1598759346": "本文",
            "entry.1282978121": "iPhone 17",
            "entry.885969465": "26.2",
            "entry.1211808836": "1.12.0",
            "entry.304834331": "a@b.jp"
        ])
    }

    @Test
    func encodesPlusAndAmpersandInBody() throws {
        let message = ContactMessage(kind: .bug, body: "1+1 & 2", email: "", device: Self.device)
        let body = try #require(String(data: message.formBody, encoding: .utf8))

        #expect(body.contains("entry.1598759346=1%2B1%20%26%202"))
    }
}

private extension ContactMessageTests {
    static let device = ContactDevice(model: "iPhone 17", system: "26.2", app: "1.12.0")
}
