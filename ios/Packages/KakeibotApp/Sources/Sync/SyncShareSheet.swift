import CloudKit
import UIKit

@MainActor
public final class SyncShareSheet: NSObject {
    private static var shown: SyncShareSheet?

    private var isStopped = false

    private let title: String
    private let onStop: @MainActor () async -> Void
    private let onFail: @MainActor () -> Void

    private init(
        title: String,
        onStop: @escaping @MainActor () async -> Void,
        onFail: @escaping @MainActor () -> Void
    ) {
        self.title = title
        self.onStop = onStop
        self.onFail = onFail
    }
}

private extension SyncShareSheet {
    final class ShareController: UICloudSharingController {
        var onDismiss: (() -> Void)?

        override func viewDidDisappear(_ animated: Bool) {
            super.viewDidDisappear(animated)

            if isBeingDismissed {
                onDismiss?()
            }
        }
    }
}

public extension SyncShareSheet {
    static func present(
        _ share: CKShare,
        on presenter: UIViewController,
        title: String,
        container: CKContainer = CKContainer(identifier: SyncEngine.containerIdentifier),
        onStop: @escaping @MainActor () async -> Void,
        onFail: @escaping @MainActor () -> Void
    ) {
        let sheet = SyncShareSheet(
            title: title,
            onStop: onStop,
            onFail: onFail
        )

        let controller = ShareController(share: share, container: container)

        controller.availablePermissions = [.allowPrivate, .allowReadWrite]
        controller.delegate = sheet

        controller.onDismiss = { [weak sheet, weak controller] in
            sheet?.close(controller?.share)
        }

        shown = sheet
        presenter.present(controller, animated: true)
    }
}

private extension SyncShareSheet {
    static let thumbnail: Data? = {
        let configuration = UIImage.SymbolConfiguration(pointSize: 120, weight: .light)
        let symbol = UIImage(systemName: "person.2.circle.fill", withConfiguration: configuration)

        return symbol?
            .withTintColor(.systemGreen, renderingMode: .alwaysOriginal)
            .pngData()
    }()

    func close(_ share: CKShare?) {
        let hasGuests = share?.participants.contains { $0.role != .owner } ?? false

        guard !hasGuests else {
            Self.shown = nil
            return
        }

        stop()
    }

    func stop() {
        Self.shown = nil

        guard !isStopped else {
            return
        }

        isStopped = true

        Task {
            await onStop()
        }
    }
}

extension SyncShareSheet: UICloudSharingControllerDelegate {
    public func cloudSharingController(
        _ csc: UICloudSharingController,
        failedToSaveShareWithError error: any Error
    ) {
        onFail()
    }

    public func itemTitle(for csc: UICloudSharingController) -> String? {
        title
    }

    public func itemThumbnailData(for csc: UICloudSharingController) -> Data? {
        Self.thumbnail
    }

    public func cloudSharingControllerDidStopSharing(_ csc: UICloudSharingController) {
        stop()
    }
}
