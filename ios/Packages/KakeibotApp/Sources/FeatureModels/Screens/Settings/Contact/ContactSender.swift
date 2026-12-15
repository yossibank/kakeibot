import Core

public struct ContactSender: Sendable {
    private let post: @Sendable (ContactMessage) async throws -> Void

    public init(_ post: @escaping @Sendable (ContactMessage) async throws -> Void) {
        self.post = post
    }
}

public enum ContactSenderError: Error {
    case unavailable
    case rejected
}

public extension ContactSender {
    static let unavailable = ContactSender { _ in
        throw ContactSenderError.unavailable
    }
}

extension ContactSender {
    @MainActor
    func deliver(
        _ message: ContactMessage,
        task: ModelTask<Never>,
        notice: ErrorNotice
    ) async -> Bool {
        do {
            try await task.attempt {
                try await post(message)
            }

            return true
        } catch {
            notice.show(Self.failedMessage)
            return false
        }
    }
}

private extension ContactSender {
    static let failedMessage = "送信できませんでした。通信を確かめてください"
}
