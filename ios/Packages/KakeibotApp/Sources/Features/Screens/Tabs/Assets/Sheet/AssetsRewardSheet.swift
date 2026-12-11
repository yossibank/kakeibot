import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct AssetsRewardSheet: View {
    @Environment(\.dismiss) private var dismiss

    let model: AssetsModel

    var body: some View {
        NavigationStack {
            VStack(spacing: Spacing.l) {
                header

                ScrollView {
                    VStack(alignment: .leading, spacing: Spacing.xxl) {
                        balanceCard

                        guideSection

                        goalSection

                        ruleSection

                        if !model.output.boughtGoals.isEmpty {
                            boughtSection
                        }

                        historySection
                    }
                    .padding(.bottom, Spacing.xxl)
                }
                .scrollIndicators(.hidden)
            }
            .padding(.horizontal, Spacing.xl)
            .padding(.top, Spacing.xl)
            .backdrop()
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(isPresented: isEditingRules) {
                RewardRuleListView(parts: model.childParts())
            }
        }
        .sheet(item: Bindable(model.state).presented.rewardChild.goal) { target in
            AssetsRewardGoalEditSheet(model: model.goalEditModel(editing: target.goal))
        }
        .undoNotice(
            model.state.notices.bought,
            message: "買ったものに移しました",
            systemImage: "bag"
        ) { id in
            model.perform {
                await $0.setPurchased(id, isPurchased: false)
            }
        }
        .onDisappear {
            model.state.notices.bought.dismiss()
        }
        .presentationSizing(.tallForm)
    }
}

private extension AssetsRewardSheet {
    var header: some View {
        SheetHeader("ごほうび貯金箱") {
            dismiss()
        }
    }

    var balanceCard: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            HStack(alignment: .firstTextBaseline) {
                AmountText(
                    model.output.rewardBalance,
                    font: .size(.largeTitle),
                    color: Palette.accentStrong
                )
                .lineLimit(1)
                .minimumScaleFactor(0.5)

                Spacer(minLength: 8)

                Image(systemName: "gift")
                    .sansFont(.title, weight: .light)
                    .foregroundStyle(Palette.accent)
            }

            if let goal = model.output.rewardGoal {
                nearestGoal(goal)
            } else {
                VStack(alignment: .leading, spacing: Spacing.xs) {
                    Text("我慢できた日に決めた額を貯めていきます")
                        .textFont(.caption)
                        .foregroundStyle(Palette.subtext)

                    Text("口座の残高は変わりません")
                        .textFont(.caption2)
                        .foregroundStyle(Palette.hint)
                }
            }
        }
        .padding(Spacing.xl)
        .card()
    }

    var guideSection: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            if isSetUp {
                Button {
                    withAnimation(.snappy) {
                        model.toggleGuide()
                    }
                } label: {
                    HStack(spacing: Spacing.s) {
                        SectionTitle("使い方")

                        Image(systemName: "chevron.down")
                            .sansFont(.caption2, weight: .semibold)
                            .foregroundStyle(Palette.accent)
                            .rotationEffect(.degrees(isGuideOpen ? 180 : 0))

                        Spacer()
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
            } else {
                SectionTitle("使い方")
            }

            if !isSetUp || isGuideOpen {
                guideCard
            }
        }
    }

    var guideCard: some View {
        VStack(alignment: .leading, spacing: 0) {
            VStack(alignment: .leading, spacing: Spacing.m) {
                guideStep(
                    1,
                    title: "ごほうびの決まりを作る",
                    note: "例：外食しなかったら ¥500"
                )

                guideStep(
                    2,
                    title: "守れた日に「今日の達成を付ける」を押す",
                    note: nil
                )

                guideStep(
                    3,
                    title: "目標の額まで貯まったら買う",
                    note: nil
                )
            }
            .padding(Spacing.l)
            .card()
        }
    }

    var ruleSection: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            HStack {
                SectionTitle("ごほうびの決まり")

                Spacer()

                ToolButton(systemImage: "pencil") {
                    model.state.presented.rewardChild.show(.rules)
                }
            }

            if model.output.rewardRules.isEmpty {
                AddButton("決まりを追加") {
                    model.state.presented.rewardChild.show(.rules)
                }
            } else {
                VStack(spacing: Spacing.m) {
                    ForEach(model.output.rewardRules, id: \.id) { rule in
                        ruleRow(rule)
                    }
                }
                .padding(Spacing.l)
                .card()
                .sharesTextScale(id: model.output.rewardRules.map(\.name))
            }
        }
    }

    func nearestGoal(_ goal: RewardGoal) -> some View {
        let remaining = model.output.remaining(to: goal)
        let progress = model.output.progress(to: goal)
        let percent = model.output.percent(to: goal)
        let note = remaining > 0 ? "あと \(Yen.text(remaining))" : "届きました"

        return VStack(alignment: .leading, spacing: Spacing.s) {
            HStack(alignment: .firstTextBaseline) {
                Text("\(goal.name) まで")
                    .textFont(.caption)
                    .foregroundStyle(Palette.text)
                    .sharedTextScale()

                Spacer(minLength: 8)

                Text(note)
                    .textFont(.caption, weight: .semibold)
                    .monospacedDigit()
                    .foregroundStyle(Palette.accent)
            }

            HStack(spacing: Spacing.s) {
                RatioBar(progress, tint: Palette.accent, height: 8)

                Text("\(percent)%")
                    .textFont(.caption2)
                    .monospacedDigit()
                    .foregroundStyle(Palette.subtext)
            }
        }
        .sharesTextScale(id: goal.name)
    }

    func guideStep(
        _ number: Int,
        title: String,
        note: String?
    ) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.m) {
            Text("\(number)")
                .textFont(.caption, weight: .semibold)
                .monospacedDigit()
                .foregroundStyle(Palette.accent)
                .frame(width: 22, height: 22)
                .background(Palette.lit.opacity(.subtle), in: Circle())

            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(title)
                    .textFont(.footnote)
                    .foregroundStyle(Palette.text)

                if let note {
                    Text(note)
                        .textFont(.caption2)
                        .foregroundStyle(Palette.subtext)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    func ruleRow(_ rule: RewardRule) -> some View {
        HStack(spacing: Spacing.m) {
            IconBadge(model.output.rewardIcon(for: rule), size: 36)

            Text(rule.name)
                .textFont(.footnote)
                .foregroundStyle(Palette.text)
                .lineLimit(2)
                .fixedSize(horizontal: false, vertical: true)

            Spacer(minLength: 8)

            AmountText(
                rule.amount,
                font: .size(.footnote),
                sign: .plus,
                color: Palette.accent
            )
        }
    }
}

private extension AssetsRewardSheet {
    var isSetUp: Bool {
        !model.output.rewardRules.isEmpty && model.output.rewardGoal != nil
    }

    var isGuideOpen: Bool {
        model.state.presented.reward.isGuideOpen
    }

    var isEditingRules: Binding<Bool> {
        Bindable(model.state).presented.rewardChild[.rules]
    }
}
