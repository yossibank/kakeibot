import Core
import DesignSystem
import SwiftUI
import WidgetKit

extension QuickRecordWidgetView {
    static let regular = Metrics(
        top: 12,
        bottom: 16,
        spacing: Spacing.xs,
        headerHeight: 32,
        gridSpacing: Spacing.s,
        tilePadding: 8,
        todaySlots: 2
    )

    static let tight = Metrics(
        top: 8,
        bottom: 8,
        spacing: Spacing.xs,
        headerHeight: 28,
        gridSpacing: Spacing.s,
        tilePadding: 8,
        todaySlots: 2
    )

    static let compact = Metrics(
        top: 8,
        bottom: 8,
        spacing: Spacing.xs,
        headerHeight: 24,
        gridSpacing: Spacing.xs,
        tilePadding: 4,
        todaySlots: 2
    )

    func metrics(fitting height: CGFloat) -> Metrics {
        let candidates = [
            Self.regular,
            Self.tight,
            Self.tight.limited(1),
            Self.compact,
            Self.compact.limited(1)
        ]

        let fitting = candidates.first { requiredHeight(of: $0) <= height }

        return fitting ?? Self.compact.limited(1)
    }

    func requiredHeight(of metrics: Metrics) -> CGFloat {
        let rows = CGFloat(rowCount)
        let tiles = rows * (tileContentHeight + metrics.tilePadding * 2)
        let grid = tiles + (rows - 1) * metrics.gridSpacing
        let base = metrics.top + metrics.headerHeight + metrics.spacing + grid + metrics.bottom

        guard isLarge else {
            return base
        }

        let slots = CGFloat(metrics.todaySlots)
        let rule = Self.ruleHeight + metrics.spacing * 2
        let records = slots * Self.recordRowHeight + (slots - 1) * Self.todaySpacing

        return base + rule + Self.todayTitleHeight + Self.todaySpacing + records
    }
}
