import Foundation
import UIKit

@MainActor
enum ReviewYearShareSheet {
    static let spinnerLead: Duration = .milliseconds(100)

    static func present(
        _ image: ReviewYearImage,
        from button: CGRect
    ) async throws {
        try await Task.sleep(for: spinnerLead)

        let url = try image.file()

        guard let presenter = topViewController() else {
            return
        }

        let controller = UIActivityViewController(activityItems: [url], applicationActivities: nil)

        controller.popoverPresentationController?.sourceView = presenter.view
        controller.popoverPresentationController?.sourceRect = presenter.view.convert(
            button,
            from: nil
        )

        await withCheckedContinuation { continuation in
            presenter.present(controller, animated: true) {
                continuation.resume()
            }
        }
    }
}

private extension ReviewYearShareSheet {
    static func topViewController() -> UIViewController? {
        let scene = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first { $0.activationState == .foregroundActive }

        var top = scene?.keyWindow?.rootViewController

        while let presented = top?.presentedViewController {
            top = presented
        }

        return top
    }
}
