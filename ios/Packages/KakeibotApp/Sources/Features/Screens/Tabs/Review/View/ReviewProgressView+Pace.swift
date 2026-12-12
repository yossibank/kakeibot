import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension ReviewProgressView {
    func paceCard(_ pace: ReviewPace) -> some View {
        let limitName = pace.limitName(unit: unit)

        return VStack(alignment: .leading, spacing: Spacing.l) {
            ReviewReportTitle(title: "いまのペース")

            ReviewReportGaugeRow(pace: pace, limitName: limitName, showsMarker: true) {
                paceVerdict(pace)
            }

            paceStats(pace)
        }
        .reviewHero()
    }

    func paceVerdict(_ pace: ReviewPace) -> some View {
        let leadColor = pace.lead >= 0 ? Palette.accent : Palette.increase
        let leadSuffix = pace.lead >= 0 ? "少ない" : "多い"
        let lead = Yen.text(abs(pace.lead))

        return VStack(alignment: .leading, spacing: Spacing.m) {
            Text(Self.verdictText(pace))
                .displayFont(.title, weight: .bold)
                .foregroundStyle(Palette.gold)
                .lineLimit(2)
                .minimumScaleFactor(0.5)
                .fixedSize(horizontal: false, vertical: true)

            Rectangle()
                .fill(Palette.line)
                .frame(height: 1)

            ReviewReportLead(
                caption: "ペースより",
                value: lead,
                suffix: leadSuffix,
                color: leadColor
            )
        }
    }

    func paceStats(_ pace: ReviewPace) -> some View {
        let limitName = pace.limitName(unit: unit)
        let projectedColor = pace.projectedLeft >= 0 ? Palette.accent : Palette.increase
        let projectedBadge = pace.projectedLeft >= 0 ? "余る見込み" : "足りない見込み"
        let spent = Yen.text(pace.spent)
        let elapsed = "\(ReviewPace.percent(pace.elapsedRatio))"
        let perDay = Yen.text(pace.perDay)
        let projected = Yen.text(abs(pace.projectedLeft))

        return Grid(horizontalSpacing: 1, verticalSpacing: 1) {
            GridRow {
                ReviewReportStatTile(
                    title: "使った",
                    systemImage: "yensign.circle",
                    value: spent,
                    note: "\(limitName) \(Yen.text(pace.limit))"
                )

                ReviewReportStatTile(
                    title: "今日までの目安",
                    systemImage: "clock",
                    value: elapsed,
                    unit: "%",
                    progress: pace.elapsedRatio
                )
            }

            GridRow {
                ReviewReportStatTile(
                    title: "残りの 1 日に使える",
                    systemImage: "sun.max",
                    value: perDay,
                    note: Self.perDayNote(pace)
                )

                ReviewReportStatTile(
                    title: "このままだと\(unit)末",
                    systemImage: "arrow.forward",
                    value: projected,
                    badge: projectedBadge,
                    color: projectedColor
                )
            }
        }
        .reviewStatGrid()
    }

    static func verdictText(_ pace: ReviewPace) -> String {
        switch (pace.basis, pace.verdict) {
        case (.budget, .onTrack): "おおむね\n順調"
        case (.budget, .fast): "少し\n早めです"
        case (.budget, .over): "予算を\n超えました"
        case (.average, .onTrack): "いつも\nどおり"
        case (.average, .fast): "いつもより\n早め"
        case (.average, .over): "いつもより\n多め"
        }
    }

    static func perDayNote(_ pace: ReviewPace) -> String {
        guard pace.remaining > 0 else {
            return "\(Yen.text(-pace.remaining)) 超えています"
        }

        return "\(Yen.text(pace.remaining)) ÷ \(pace.daysLeft) 日"
    }
}
