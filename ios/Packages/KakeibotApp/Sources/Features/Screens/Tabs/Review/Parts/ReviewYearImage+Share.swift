import DesignSystem
import Foundation
import UIKit

extension ReviewYearImage {
    private static let spinnerLead: Duration = .milliseconds(100)

    @MainActor
    func share(from button: CGRect) async throws {
        try await Task.sleep(for: Self.spinnerLead)

        let url = try file()

        guard
            let presenter = UIApplication.shared.topViewController,
            !presenter.isBeingPresented,
            !presenter.isBeingDismissed
        else {
            throw CocoaError(.userCancelled)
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
