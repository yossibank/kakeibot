import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct ReviewProgressView: View {
    let pace: ReviewPace?
    let year: ReviewYearProgress?
    let unit: String
    let currentName: String
    let goals: [ReviewGoalItem]
    let closingTitle: String
    let closingDate: LocalDate
    let closingDaysLeft: Int
    let nextGoalTitle: String
    let previousTitle: String
    let onOpenPrevious: () -> Void
    let onOpenMonth: (ReviewYearProgress.Month) -> Void

    var body: some View {
        VStack(spacing: Spacing.m) {
            if let pace {
                paceCard(pace)
            }

            if let year {
                yearCard(year)
            }

            ForEach(goals) { item in
                goalCard(item)
            }

            closingCard
        }
    }
}

private extension ReviewProgressView {
    var closingCard: some View {
        VStack(alignment: .leading, spacing: Spacing.l) {
            ReviewReportTitle(title: closingTitle)

            closingHead

            closingSteps

            BandLinkButton(previousTitle, action: onOpenPrevious)
        }
        .padding(Spacing.xl)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card(cornerRadius: Radius.xxl)
    }

    var closingHead: some View {
        let day = closingDate.monthDayText

        return HStack(alignment: .top, spacing: Spacing.s) {
            VStack(alignment: .leading, spacing: Spacing.s) {
                HStack(alignment: .lastTextBaseline, spacing: Spacing.xs) {
                    Text(day)
                        .displayFont(.largeTitle, weight: .bold)
                        .foregroundStyle(Palette.accent)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)

                    Text("に届きます")
                        .displayFont(.callout, weight: .bold)
                        .foregroundStyle(Palette.text)
                        .fixedSize()
                }

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: Spacing.s) {
                        daysLeftChip

                        closingNote
                    }

                    VStack(alignment: .leading, spacing: Spacing.s) {
                        daysLeftChip

                        closingNote
                    }
                }
            }

            Spacer(minLength: 0)

            envelope
        }
    }

    var closingSteps: some View {
        VStack(spacing: Spacing.xs) {
            closingRow(1, "checkmark.seal", "一手の答え合わせ", "決めた一手を守れたか")
            closingRow(2, "arrow.up.arrow.down", "いつもと比べる", "多めと少なめのカテゴリ")
            closingRow(3, "sparkles", "よかったこと", "減らせた所と続いたこと")
            closingRow(4, "flag", nextGoalTitle, "AI が次の目標を 1 つ決めます")
        }
        .background(alignment: .leading) {
            Rectangle()
                .fill(Self.pathFill)
                .frame(width: 2)
                .frame(width: 40)
                .padding(.vertical, Spacing.xxl)
        }
    }

    var daysLeftChip: some View {
        ReviewReportChip(systemImage: "hourglass", title: "あと \(closingDaysLeft) 日")
            .fixedSize()
    }

    var closingNote: some View {
        Text("締めると、AI がまとめます")
            .textFont(.caption)
            .foregroundStyle(Palette.subtext)
            .fixedSize()
    }

    var envelope: some View {
        ZStack {
            Image(systemName: "envelope")
                .sansFont(.display, weight: .ultraLight)
                .foregroundStyle(Palette.accent.opacity(.medium))

            Circle()
                .fill(Palette.gold)
                .frame(width: 14, height: 14)
                .shadow(color: Palette.accent.opacity(.muted), radius: 3, y: 2)
                .offset(y: 6)
        }
        .frame(width: 64, height: 56)
    }

    func closingRow(
        _ number: Int,
        _ systemImage: String,
        _ title: String,
        _ detail: String
    ) -> some View {
        HStack(spacing: Spacing.m) {
            Image(systemName: systemImage)
                .sansFont(.callout, weight: .semibold)
                .foregroundStyle(Palette.accent)
                .frame(width: 40, height: 40)
                .background(Palette.cardTop, in: .rect(cornerRadius: ReviewReportRadius.block))
                .overlay {
                    RoundedRectangle(cornerRadius: ReviewReportRadius.block)
                        .strokeBorder(Palette.accent.opacity(.medium), lineWidth: 1.5)
                }
                .shadow(color: Palette.accent.opacity(.subtle), radius: 3, y: 2)
                .overlay(alignment: .topTrailing) {
                    Text("\(number)")
                        .sansFont(.caption2, weight: .heavy)
                        .foregroundStyle(Palette.cardBottom)
                        .frame(width: 16, height: 16)
                        .background(Palette.gold, in: Circle())
                        .offset(x: 5, y: -5)
                }

            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(title)
                    .displayFont(.subheadline, weight: .bold)
                    .foregroundStyle(Palette.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Text(detail)
                    .textFont(.caption)
                    .foregroundStyle(Palette.subtext)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, Spacing.xs)
    }
}

private extension ReviewProgressView {
    static var pathFill: LinearGradient {
        LinearGradient(
            colors: [Palette.lit.opacity(.strong), Palette.lit.opacity(.subtle)],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}
