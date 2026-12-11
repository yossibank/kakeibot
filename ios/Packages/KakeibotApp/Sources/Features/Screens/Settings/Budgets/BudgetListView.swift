import Core
import DesignSystem
import FeatureModels
import SwiftUI

public struct BudgetListView: View {
    @State var model: BudgetListModel

    public init(model: BudgetListModel) {
        _model = State(initialValue: model)
    }

    public var body: some View {
        content
            .errorBanner(model.state.notices.error)
            .budgetKeypad(model)
            .toolbar(.hidden, for: .navigationBar)
            .haptic(.selection, trigger: model.input.budgets)
            .task {
                await model.load()
            }
    }
}

extension BudgetListView {
    var periodText: String {
        "\(model.input.month.month)月（\(model.output.periodText)）から使う額"
    }

    var recurringText: String {
        "この月の固定費は \(Yen.text(model.output.recurringExpense))。予算の目安にできます"
    }

    @ViewBuilder
    func amountValue(
        _ amount: Int?,
        size: FontSize,
        weight: Font.Weight = .regular
    ) -> some View {
        if let amount {
            AmountText(amount, font: .size(size, weight: weight), color: Palette.accentStrong)
        } else {
            Text("なし")
                .displayFont(size, weight: weight)
                .foregroundStyle(Palette.hint)
        }
    }

    func usageLine(_ usage: BudgetUsage) -> some View {
        VStack(spacing: Spacing.xs) {
            BudgetUsageBar(usage)

            HStack {
                Text("使った額 \(Yen.text(usage.spent))")

                Spacer()

                Text(usage.remainingText)
                    .foregroundStyle(usage.tint)
                    .contentTransition(.numericText())
            }
            .textFont(.caption2)
            .monospacedDigit()
            .foregroundStyle(Palette.subtext)
        }
    }

    func openDrawer(_ target: BudgetListModel.Target) {
        withAnimation(.snappy) {
            model.startEditing(target)
        }
    }
}

private extension BudgetListView {
    var content: some View {
        VStack(spacing: SettingsSpacing.header) {
            SettingsBackHeader("予算", hint: hint)

            SettingsIntroCard(
                systemImage: "chart.bar",
                headline: ("月に使う額を", "カテゴリ別に決めます"),
                notes: [
                    .init("calendar", "変えた額はこの月から使います"),
                    .init("clock.arrow.circlepath", "前の月の額はそのまま残ります")
                ],
                hint: hint
            )

            ScrollView {
                VStack(alignment: .leading, spacing: SettingsSpacing.section) {
                    totalCard

                    SettingsSwitch(
                        title: "残りを繰り越す",
                        detail: "使いすぎた分は、次の月の予算から引きます",
                        systemImage: "arrow.turn.down.right",
                        isOn: model.output.isCarryoverOn
                    ) { isOn in
                        model.perform {
                            await $0.setCarryover(isOn)
                        }
                    }

                    budgetedSection

                    unbudgetedSection
                }
                .padding(.vertical, Spacing.s)
            }
            .scrollIndicators(.hidden)
            .undoNotice(
                model.state.notices.cleared,
                message: model.output.clearedMessage,
                systemImage: "chart.bar"
            ) { cleared in
                model.perform {
                    await $0.restore(cleared)
                }
            }
            .undoNotice(
                model.state.notices.resetFrom,
                message: "繰越を 0 に戻しました",
                systemImage: "arrow.counterclockwise"
            ) { start in
                model.perform {
                    await $0.restoreCarryover(from: start)
                }
            }
        }
        .padding(.horizontal, SettingsSpacing.side)
        .padding(.top, SettingsSpacing.top)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .backdrop()
    }

    @ViewBuilder
    var budgetedSection: some View {
        if !model.output.budgeted.isEmpty {
            VStack(alignment: .leading, spacing: Spacing.s) {
                HStack {
                    SettingsSectionTitle("カテゴリごと")

                    Spacer()

                    Text("合計 \(Yen.text(model.output.categoriesTotal))")
                        .textFont(.caption2)
                        .monospacedDigit()
                        .foregroundStyle(Palette.subtext)
                        .padding(.trailing, Spacing.s)
                }

                rowsCard(model.output.budgeted, row: categoryRow)
            }
        }
    }

    @ViewBuilder
    var unbudgetedSection: some View {
        if !model.output.unbudgeted.isEmpty {
            VStack(alignment: .leading, spacing: Spacing.s) {
                HStack {
                    SettingsSectionTitle("予算なし")

                    Spacer()

                    Text("\(model.output.unbudgeted.count) カテゴリ")
                        .textFont(.caption2)
                        .monospacedDigit()
                        .foregroundStyle(Palette.subtext)
                        .padding(.trailing, Spacing.s)
                }

                rowsCard(model.output.unbudgeted, row: plainRow)
            }
        }
    }

    func categoryRow(_ category: EntryCategory) -> some View {
        let amount = model.output.amount(for: category.id)
        let usage = model.output.usage(for: category.id)
        let spent = model.output.spent(for: category.id)

        return Button {
            openDrawer(.category(category))
        } label: {
            VStack(spacing: Spacing.s) {
                HStack(spacing: Spacing.m) {
                    IconBadge(model.output.icon(for: category), size: 28)

                    Text(category.name)
                        .textFont(.subheadline)
                        .foregroundStyle(Palette.text)

                    Spacer()

                    amountValue(amount, size: .callout)

                    EditBadge(size: 16)
                }

                if let usage {
                    usageLine(usage)
                        .padding(.leading, 40)
                } else if spent > 0 {
                    Text("使った額 \(Yen.text(spent))")
                        .textFont(.caption2)
                        .monospacedDigit()
                        .foregroundStyle(Palette.subtext)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.leading, 40)
                }
            }
            .padding(.vertical, Spacing.m)
            .frame(minHeight: 52)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    func plainRow(_ category: EntryCategory) -> some View {
        let spent = model.output.spent(for: category.id)

        return Button {
            openDrawer(.category(category))
        } label: {
            HStack(spacing: Spacing.m) {
                IconBadge(model.output.icon(for: category), size: 28)

                Text(category.name)
                    .textFont(.footnote)
                    .foregroundStyle(Palette.text)
                    .lineLimit(1)

                Spacer(minLength: 8)

                if spent > 0 {
                    Text("使った額 \(Yen.text(spent))")
                        .textFont(.caption2)
                        .monospacedDigit()
                        .foregroundStyle(Palette.subtext)
                        .lineLimit(1)
                        .layoutPriority(1)
                }

                Image(systemName: "plus")
                    .sansFont(.footnote)
                    .foregroundStyle(Palette.hint)
                    .frame(width: 16, height: 16)
            }
            .padding(.vertical, Spacing.s)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    func rowsCard(
        _ categories: [EntryCategory],
        row: @escaping (EntryCategory) -> some View
    ) -> some View {
        VStack(spacing: 0) {
            ForEach(categories) { category in
                row(category)

                if category.id != categories.last?.id {
                    Hairline()
                }
            }
        }
        .padding(.horizontal, Spacing.l)
        .card()
    }
}

private extension BudgetListView {
    var hint: SettingsFold {
        SettingsFold(\.hint, in: model)
    }
}

#Preview {
    if let parts = ScreenParts.preview() {
        NavigationStack {
            BudgetListView(
                model: BudgetListModel(
                    parts: parts,
                    today: LocalDate(Date(), in: .current)
                )
            )
        }
    }
}
