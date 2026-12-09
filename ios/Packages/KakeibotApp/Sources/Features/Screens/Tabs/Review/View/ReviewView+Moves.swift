import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension ReviewView {
    func moveCard(_ moves: [ReviewModel.Move]) -> some View {
        let total = ReviewModel.total(of: moves)
        let ratio = model.output.repaymentRatio(in: moves)
        let repaidPercent = Int((ratio * 100).rounded())

        return VStack(alignment: .leading, spacing: Spacing.m) {
            VStack(alignment: .leading, spacing: 0) {
                CardHeader("返済と積立", systemImage: "arrow.left.arrow.right") {
                    AmountText(total, font: .size(.headline), color: Palette.accentStrong)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }

                Text("支出には数えていません")
                    .textFont(.caption2)
                    .foregroundStyle(Palette.hint)
            }

            VStack(spacing: Spacing.s) {
                SplitBar(
                    ratio,
                    leading: Palette.accent,
                    trailing: Palette.accent.opacity(.medium)
                )

                HStack {
                    moveLegend(
                        "返済",
                        percent: repaidPercent,
                        color: Palette.accent
                    )

                    Spacer()

                    moveLegend(
                        "積立",
                        percent: 100 - repaidPercent,
                        color: Palette.accent.opacity(.medium)
                    )
                }
            }

            VStack(spacing: 0) {
                ForEach(moves) { move in
                    Button {
                        model.state.presented.sheet.show(.share(model.output.share(of: move)))
                    } label: {
                        moveRow(move)
                    }
                    .buttonStyle(.plain)
                    .topHairline()
                }
            }
        }
        .padding(.horizontal, Spacing.l)
        .padding(.bottom, Spacing.s)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
        .sharesTextScale(id: moves.map(\.wallet.name))
    }
}

private extension ReviewView {
    func moveLegend(
        _ title: String,
        percent: Int,
        color: Color
    ) -> some View {
        HStack(spacing: Spacing.xs) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)

            Text("\(title) \(percent)%")
                .textFont(.caption2)
                .monospacedDigit()
                .foregroundStyle(Palette.subtext)
        }
    }

    func moveRow(_ move: ReviewModel.Move) -> some View {
        HStack(spacing: Spacing.m) {
            IconBadge(move.icon, size: 32)

            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(move.wallet.name)
                    .textFont(.subheadline)
                    .foregroundStyle(Palette.text)
                    .sharedTextScale()

                if let note = Self.moveNote(of: move) {
                    Text(note)
                        .textFont(.caption2)
                        .monospacedDigit()
                        .foregroundStyle(Palette.subtext)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                }
            }

            Spacer(minLength: 8)

            AmountText(move.amount, font: .style(.subheadline), color: Palette.accentStrong)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            DisclosureMark()
        }
        .padding(.vertical, Spacing.s)
        .contentShape(.rect)
    }
}

private extension ReviewView {
    static func moveNote(of move: ReviewModel.Move) -> String? {
        guard move.wallet.archivedAt == nil else {
            return nil
        }

        let balance = Yen.text(abs(move.balance))

        guard move.wallet.kind == .loan else {
            return "評価額 \(balance)"
        }

        guard move.balance < 0 else {
            return "返し終わりました"
        }

        guard let payoff = move.payoff else {
            return "残り \(balance)"
        }

        return "残り \(balance)・あと \(payoff.count) 回"
    }
}
