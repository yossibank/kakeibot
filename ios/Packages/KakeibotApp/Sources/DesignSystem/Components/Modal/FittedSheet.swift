import SwiftUI
import UIKit

public struct FittedSheet<Content: View>: View {
    @State private var contentHeight: CGFloat = 0

    let anchor: UnitPoint?
    let content: Content

    public init(
        anchor: UnitPoint? = nil,
        @ViewBuilder content: () -> Content
    ) {
        self.anchor = anchor
        self.content = content()
    }

    public var body: some View {
        ScrollView {
            content
                .padding(.horizontal, Spacing.xl)
                .padding(.top, 28)
                .padding(.bottom, Spacing.m)
                .onGeometryChange(for: CGFloat.self) { proxy in
                    proxy.size.height
                } action: { height in
                    contentHeight = height
                }
        }
        .scrollBounceBehavior(.basedOnSize)
        .defaultScrollAnchor(anchor)
        .background {
            let height = max(contentHeight, 120)

            FittedDetent(height: height)
        }
        .presentationDragIndicator(.visible)
        .presentationBackground(Palette.panel)
        .presentationSizing(.form.fitted(horizontal: false, vertical: true))
    }
}

private struct FittedDetent {
    let height: CGFloat
}

extension FittedDetent: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> FittedDetentController {
        FittedDetentController()
    }

    func updateUIViewController(
        _ controller: FittedDetentController,
        context: Context
    ) {
        controller.height = height
    }
}

private final class FittedDetentController: UIViewController {
    var height: CGFloat = 0 {
        didSet {
            if height != oldValue {
                apply(animated: isAppeared)
            }
        }
    }

    private var isAppeared = false

    override func viewIsAppearing(_ animated: Bool) {
        super.viewIsAppearing(animated)

        apply(animated: false)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)

        isAppeared = true
    }
}

private extension FittedDetentController {
    func apply(animated: Bool) {
        guard let sheet = sheetPresentationController else {
            return
        }

        let height = height

        let change = {
            sheet.detents = [.custom { _ in height }]
        }

        if animated {
            sheet.animateChanges(change)
        } else {
            change()
        }
    }
}
