import SwiftUI

struct HomeSectionCardLayout: Layout {
    let scale: CGFloat

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) -> CGSize {
        guard let card = subviews.first else {
            return .zero
        }

        let width = proposal.width ?? 0
        let size = card.sizeThatFits(ProposedViewSize(width: width / scale, height: nil))

        return CGSize(width: width, height: size.height * scale)
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) {
        let width = bounds.width / scale

        subviews.first?.place(
            at: bounds.origin,
            anchor: .topLeading,
            proposal: ProposedViewSize(width: width, height: nil)
        )
    }
}
