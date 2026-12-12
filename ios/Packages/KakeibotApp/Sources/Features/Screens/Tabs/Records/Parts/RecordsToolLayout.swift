import SwiftUI

struct RecordsToolLayout: Layout {
    let spacing: CGFloat
    let minLeadingWidth: CGFloat

    func sizeThatFits(
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) -> CGSize {
        let trailing = subviews[1].sizeThatFits(.unspecified)
        let width = proposal.width ?? minLeadingWidth + spacing + trailing.width
        let leadingWidth = leadingWidth(in: width, trailing: trailing)
        let leading = subviews[0].sizeThatFits(ProposedViewSize(width: leadingWidth, height: nil))
        let isRow = fitsInRow(width, trailing: trailing)
        let rowHeight = max(leading.height, trailing.height)
        let stackedHeight = leading.height + spacing + trailing.height
        return CGSize(width: width, height: isRow ? rowHeight : stackedHeight)
    }

    func placeSubviews(
        in bounds: CGRect,
        proposal: ProposedViewSize,
        subviews: Subviews,
        cache: inout ()
    ) {
        let trailing = subviews[1].sizeThatFits(.unspecified)
        let isRow = fitsInRow(bounds.width, trailing: trailing)
        let leadingWidth = leadingWidth(in: bounds.width, trailing: trailing)
        let trailingY = isRow ? bounds.minY : bounds.maxY - trailing.height

        subviews[0].place(
            at: CGPoint(x: bounds.minX, y: bounds.minY),
            anchor: .topLeading,
            proposal: ProposedViewSize(width: leadingWidth, height: nil)
        )

        subviews[1].place(
            at: CGPoint(x: bounds.maxX, y: trailingY),
            anchor: .topTrailing,
            proposal: ProposedViewSize(trailing)
        )
    }
}

private extension RecordsToolLayout {
    func fitsInRow(
        _ width: CGFloat,
        trailing: CGSize
    ) -> Bool {
        minLeadingWidth + spacing + trailing.width <= width
    }

    func leadingWidth(
        in width: CGFloat,
        trailing: CGSize
    ) -> CGFloat {
        fitsInRow(width, trailing: trailing) ? width - spacing - trailing.width : width
    }
}
