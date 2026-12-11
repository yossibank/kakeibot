import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension ReviewClosingView {
    func specialCard(_ special: ReviewClosing.Special) -> some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            specialHeader(special)

            specialFooter(special)
        }
        .padding(Spacing.l)
        .background {
            RoundedRectangle(cornerRadius: ReviewReportRadius.panel)
                .fill(Self.specialGlow)
                .overlay {
                    RoundedRectangle(cornerRadius: ReviewReportRadius.panel)
                        .strokeBorder(Palette.caution.opacity(.muted))
                }
        }
    }
}

private extension ReviewClosingView {
    func specialHeader(_ special: ReviewClosing.Special) -> some View {
        let date = special.date.monthDayText

        return HStack(spacing: Spacing.m) {
            Image(systemName: "sparkles")
                .sansFont(.small, weight: .bold)
                .foregroundStyle(Palette.cardBottom)
                .frame(width: 32, height: 32)
                .background(Self.specialFill, in: .rect(cornerRadius: ReviewReportRadius.block))

            VStack(alignment: .leading, spacing: 0) {
                Text("特別な支出")
                    .textFont(.caption2, weight: .bold)
                    .tracking(1.5)
                    .foregroundStyle(Palette.caution)

                Text(special.name)
                    .displayFont(style: .subheadline, weight: .bold)
                    .foregroundStyle(Palette.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }

            Spacer(minLength: 8)

            Text(date)
                .textFont(.caption2, weight: .bold)
                .foregroundStyle(Palette.caution)
                .monospacedDigit()
                .padding(.horizontal, Spacing.s)
                .padding(.vertical, Spacing.xxs)
                .overlay {
                    Capsule()
                        .strokeBorder(Palette.caution.opacity(.medium))
                }
                .fixedSize()
        }
    }

    func specialFooter(_ special: ReviewClosing.Special) -> some View {
        let amount = ReviewYen.number(special.amount)

        return HStack(alignment: .lastTextBaseline, spacing: Spacing.s) {
            Text("平均の計算から外しています")
                .textFont(.caption)
                .foregroundStyle(Palette.subtext)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Spacer(minLength: 0)

            HStack(alignment: .lastTextBaseline, spacing: Spacing.xxs) {
                Text(amount)
                    .displayFont(.headline, weight: .bold)
                    .monospacedDigit()

                Text("円")
                    .displayFont(.small, weight: .bold)
            }
            .foregroundStyle(Palette.caution)
            .fixedSize()
        }
        .padding(.top, Spacing.m)
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Palette.caution.opacity(.soft))
                .frame(height: 1)
        }
    }
}

private extension ReviewClosingView {
    static var specialFill: LinearGradient {
        LinearGradient(
            colors: [Palette.caution.opacity(.medium), Palette.caution],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var specialGlow: LinearGradient {
        LinearGradient(
            colors: [Palette.caution.opacity(.subtle), Palette.caution.opacity(.faint)],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }
}
