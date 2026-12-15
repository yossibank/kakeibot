import Core
import FeatureModels
import Foundation

extension ContactSender {
    static let live = Self { message in
        guard let url = URL(string: ContactMessage.formAddress) else {
            throw ContactSenderError.unavailable
        }

        var request = URLRequest(url: url, timeoutInterval: 20)

        request.httpMethod = "POST"

        request.setValue(
            "application/x-www-form-urlencoded; charset=utf-8",
            forHTTPHeaderField: "Content-Type"
        )

        request.httpBody = message.formBody

        let (_, response) = try await URLSession.shared.data(for: request)

        guard let status = (response as? HTTPURLResponse)?.statusCode,
              (200..<300).contains(status) else {
            throw ContactSenderError.rejected
        }
    }
}
