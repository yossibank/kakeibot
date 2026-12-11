import Core
import DesignSystem
import SwiftUI

struct FeatureArtMiniHome: View {
    var body: some View {
        FeatureArtCanvas(width: Self.width, height: Self.height) {
            screen
        }
    }
}

private extension FeatureArtMiniHome {
    var screen: some View {
        VStack(spacing: Spacing.m) {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
                Text("11月")
                    .displayFont(.callout)
                    .tracking(3)
                    .foregroundStyle(Palette.accent)

                Text("11/1〜11/30")
                    .textFont(.caption)
                    .foregroundStyle(Palette.subtext)

                Spacer(minLength: 0)

                ForEach(["bell", "gearshape"], id: \.self) { symbol in
                    Image(systemName: symbol)
                        .sansFont(.callout, weight: .light)
                        .foregroundStyle(Palette.accent)
                        .frame(width: 36, height: 36)
                        .overlay {
                            Circle()
                                .stroke(Palette.outline, lineWidth: 1)
                        }
                }
            }

            dialCard

            recentCard

            Spacer(minLength: 0)
        }
        .padding(.horizontal, Spacing.m)
        .padding(.top, Spacing.s)
    }

    var dialCard: some View {
        VStack(spacing: Spacing.s) {
            ZStack(alignment: .bottom) {
                HalfDial(progress: 0.62)

                VStack(spacing: Spacing.xxs) {
                    Text("今月あといくら")
                        .textFont(.caption2)
                        .tracking(4)
                        .foregroundStyle(Palette.accent)

                    AmountText(
                        FeatureArtSample.remaining,
                        font: .size(.title, weight: .bold),
                        color: Palette.accentStrong
                    )
                }
                .padding(.horizontal, 28)
            }
            .frame(width: 236)

            Text("予算 \(Yen.text(200_000))")
                .textFont(.caption)
                .monospacedDigit()
                .foregroundStyle(Palette.subtext)

            HStack(spacing: 0) {
                summary("今日の支出", amount: FeatureArtSample.todayExpense)
                summary("今月の支出", amount: FeatureArtSample.monthExpense)
            }
            .padding(.top, Spacing.xs)
        }
        .padding(.vertical, Spacing.l)
        .padding(.horizontal, Spacing.m)
        .frame(maxWidth: .infinity)
        .card()
    }

    var recentCard: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            Text("最近の記録")
                .textFont(.caption)
                .tracking(3)
                .foregroundStyle(Palette.accent)

            ForEach(FeatureArtSample.items, id: \.self) { item in
                HStack(spacing: Spacing.s) {
                    Circle()
                        .fill(Palette.lit.opacity(.subtle))
                        .frame(width: 26, height: 26)

                    Text(item.name)
                        .textFont(.subheadline)
                        .foregroundStyle(Palette.text)

                    Spacer(minLength: 0)

                    AmountText(
                        item.amount,
                        font: .size(.callout, weight: .medium),
                        color: Palette.text
                    )
                }
            }
        }
        .padding(Spacing.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }

    func summary(
        _ title: String,
        amount: Int
    ) -> some View {
        VStack(spacing: Spacing.xxs) {
            Text(title)
                .textFont(.caption2)
                .foregroundStyle(Palette.subtext)

            AmountText(amount, font: .size(.callout, weight: .bold), color: Palette.text)
        }
        .frame(maxWidth: .infinity)
    }
}

private extension FeatureArtMiniHome {
    static let width: CGFloat = 300
    static let height: CGFloat = 536
}
