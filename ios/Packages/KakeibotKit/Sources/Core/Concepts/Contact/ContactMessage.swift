import Foundation

public struct ContactMessage: Hashable, Sendable {
    public let kind: ContactKind
    public let body: String
    public let email: String
    public let device: ContactDevice

    public init(
        kind: ContactKind,
        body: String,
        email: String,
        device: ContactDevice
    ) {
        self.kind = kind
        self.body = body
        self.email = email
        self.device = device
    }
}

public extension ContactMessage {
    static let maxLength = 1000

    static func feedback(
        topic: FeedbackTopic,
        areas: Set<FeedbackArea>,
        text: String,
        email: String,
        device: ContactDevice
    ) -> ContactMessage {
        let picked = FeedbackArea.allCases.filter(areas.contains)
        let area = picked.isEmpty ? [] : ["画面：" + picked.map(\.title).joined(separator: "・")]

        return ContactMessage(
            kind: .request,
            body: lines(["【\(topic.title)】"] + area, text: text),
            email: email,
            device: device
        )
    }

    static func support(
        topic: SupportTopic,
        since: SupportSince?,
        text: String,
        email: String,
        device: ContactDevice
    ) -> ContactMessage {
        let when = since.map { ["いつから：" + $0.title] } ?? []

        return ContactMessage(
            kind: topic.kind,
            body: lines(["【\(topic.title)】"] + when, text: text),
            email: email,
            device: device
        )
    }

    static func isEmail(_ text: String) -> Bool {
        let parts = text.split(separator: "@", omittingEmptySubsequences: false)

        guard parts.count == 2,
              let domain = parts.last else {
            return false
        }

        return !parts[0].isEmpty
            && domain.contains(".")
            && !domain.hasPrefix(".")
            && !domain.hasSuffix(".")
            && !text.contains(where: \.isWhitespace)
    }
}

private extension ContactMessage {
    static func lines(
        _ head: [String],
        text: String
    ) -> String {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        return (head + (text.isEmpty ? [] : ["", text])).joined(separator: "\n")
    }
}
