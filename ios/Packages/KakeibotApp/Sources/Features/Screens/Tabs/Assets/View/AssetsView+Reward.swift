import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension AssetsView {
    var rewardCard: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            Button {
                model.present(.reward)
            } label: {
                rewardCardBody
            }
            .buttonStyle(.plain)

            if model.output.rewardGoal == nil {
                AddButton("欲しい物を目標にする") {
                    model.present(.newGoal)
                }
            }

            Button(action: onMarkReward) {
                Label("今日の達成を付ける", systemImage: "gift")
                    .textFont(.footnote)
                    .foregroundStyle(Palette.accent)
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .overlay {
                        Capsule()
                            .stroke(Palette.accent.opacity(.medium), lineWidth: 1)
                    }
                    .contentShape(Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, Spacing.l)
        .padding(.bottom, Spacing.l)
        .card()
        .overlay {
            if model.output.isRewardGoalReached {
                RoundedRectangle(cornerRadius: corner.radius(Radius.xxl))
                    .strokeBorder(Palette.accent, lineWidth: 1.5)
                    .glow(Palette.accent, radius: 10)
                    .phaseAnimator([false, true]) { content, isLit in
                        let opacity = isLit ? 1 : 0.3

                        content
                            .opacity(opacity)
                    } animation: { _ in
                        .easeInOut(duration: 1.4)
                    }
                    .allowsHitTesting(false)
            }
        }
    }
}

private extension AssetsView {
    var rewardCardBody: some View {
        VStack(alignment: .leading, spacing: 0) {
            CardHeader("ごほうび貯金箱", systemImage: "gift.fill") {
                if model.output.isRewardGoalReached {
                    Text("目標に届きました")
                        .textFont(.caption2, weight: .semibold)
                        .foregroundStyle(Palette.background)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .padding(.horizontal, Spacing.m)
                        .padding(.vertical, Spacing.xs)
                        .background(Palette.accent, in: .capsule)
                }

                DisclosureMark()
            }

            rewardContent
        }
        .contentShape(.rect)
    }

    var rewardContent: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            VStack(alignment: .leading, spacing: Spacing.xs) {
                AmountText(
                    model.output.rewardBalance,
                    font: .size(.title),
                    color: Palette.accentStrong
                )
                .lineLimit(1)
                .minimumScaleFactor(0.5)

                Text("我慢できた日に決めた額を貯めていきます")
                    .textFont(.caption)
                    .foregroundStyle(Palette.subtext)

                Text("口座の残高は変わりません")
                    .textFont(.caption2)
                    .foregroundStyle(Palette.hint)
            }

            if let goal = model.output.rewardGoal {
                goalLine(goal)
            }

            if !model.output.recentRewards.isEmpty {
                VStack(spacing: Spacing.s) {
                    ForEach(model.output.recentRewards) { log in
                        rewardRow(log)
                    }
                }
            }
        }
    }

    func goalLine(_ goal: RewardGoal) -> some View {
        let remaining = model.output.remaining(to: goal)
        let progress = model.output.progress(to: goal)
        let note = remaining > 0 ? "あと \(Yen.text(remaining))" : "届きました"

        return VStack(alignment: .leading, spacing: Spacing.s) {
            Text("\(goal.name) まで")
                .textFont(.caption, weight: .semibold)
                .foregroundStyle(Palette.text)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            RatioBar(progress, tint: Palette.accent)

            HStack(alignment: .firstTextBaseline) {
                Text("目標 \(Yen.text(goal.targetAmount))")
                    .textFont(.caption2)
                    .foregroundStyle(Palette.subtext)

                Spacer(minLength: 8)

                Text(note)
                    .textFont(.caption, weight: .semibold)
                    .foregroundStyle(Palette.accent)
            }
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.8)
        }
    }

    func rewardRow(_ log: RewardLog) -> some View {
        let rule = model.output.rewardRule(for: log)
        let icon = rule.flatMap { model.output.rewardIcon(for: $0) }

        return HStack(spacing: Spacing.m) {
            IconBadge(icon, size: 26)

            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(rule?.name ?? "")
                    .textFont(.footnote)
                    .foregroundStyle(Palette.text)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                Text(log.date.monthDayText)
                    .textFont(.caption2)
                    .monospacedDigit()
                    .foregroundStyle(Palette.subtext)
            }

            Spacer(minLength: 8)

            AmountText(log.amount, font: .style(.footnote), sign: .plus, color: Palette.accent)
        }
    }
}
