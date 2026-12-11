import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct AssetsAdjustmentSheet: View {
    @State private var model: AssetsAdjustmentModel

    @Environment(\.themeStyle.corner) private var corner

    init(model: AssetsAdjustmentModel) {
        _model = State(initialValue: model)
    }

    var body: some View {
        FittedSheet {
            content
        }
        .errorBanner(model.state.notices.error)
        .editSheet(model.flow)
    }
}

extension AssetsAdjustmentSheet {
    var content: some View {
        VStack(spacing: Spacing.xl) {
            header

            VStack(spacing: Spacing.s) {
                balances

                outcome
            }

            Keypad(
                calculator: model.state.submodels.calculator,
                showsTax: false,
                onKey: model.press
            )

            PrimaryButton(model.output.saveTitle) {
                model.flow.save()
            }
            .disabled(!model.flow.output.canSave)
        }
    }
}

private extension AssetsAdjustmentSheet {
    var header: some View {
        HStack {
            RingButton(systemImage: "xmark") {
                model.flow.close()
            }
            .frame(width: Self.slotSize, alignment: .leading)

            Spacer()

            SheetTitle("残高を合わせる", wraps: false)

            Spacer()

            Color.clear
                .frame(width: Self.slotSize, height: Self.slotSize)
        }
    }

    var balances: some View {
        VStack(spacing: 0) {
            HStack(spacing: Spacing.m) {
                IconBadge(model.input.icon, size: Self.iconSize)

                Text(model.input.wallet.name)
                    .textFont(.subheadline, weight: .semibold)
                    .foregroundStyle(Palette.text)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                Spacer(minLength: 8)

                VStack(alignment: .trailing, spacing: Spacing.xxs) {
                    Text("記録の残高")
                        .textFont(.caption2)
                        .foregroundStyle(Palette.subtext)

                    AmountText(
                        model.input.balance,
                        font: .size(.subheadline, weight: .semibold),
                        color: Palette.subtext
                    )
                    .strikethrough(model.output.canSave, color: Palette.subtext)
                    .lineLimit(1)
                }
                .fixedSize()
            }
            .padding(.bottom, Spacing.l)

            HStack(spacing: Spacing.m) {
                Text("実際の残高")
                    .textFont(.subheadline, weight: .semibold)
                    .foregroundStyle(Palette.text)
                    .fixedSize()

                actualField
            }
            .padding(.top, Spacing.l)
            .topHairline()
        }
        .padding(Spacing.l)
        .card()
    }

    var actualField: some View {
        let shape = RoundedRectangle(cornerRadius: corner.radius(Radius.m))

        return HStack(spacing: Spacing.xs) {
            if model.output.isTyped {
                AmountText(
                    model.state.submodels.calculator.amount,
                    font: .size(.title, weight: .bold),
                    color: Palette.accentStrong
                )
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .contentTransition(.numericText())
                .animation(.snappy, value: model.state.submodels.calculator.amount)
            } else {
                Text("¥")
                    .displayFont(.title, weight: .bold)
                    .foregroundStyle(Palette.hint)
            }

            Capsule()
                .fill(Palette.accent)
                .frame(width: 2, height: 28)
        }
        .padding(.horizontal, Spacing.m)
        .frame(maxWidth: .infinity, minHeight: Self.fieldHeight, alignment: .trailing)
        .background(Palette.lit.opacity(.subtle), in: shape)
        .overlay {
            shape
                .strokeBorder(Palette.accent, lineWidth: 1.5)
        }
    }

    var outcome: some View {
        let shape = RoundedRectangle(cornerRadius: corner.radius(Radius.l))
        let isReady = model.output.canSave

        return HStack(spacing: Spacing.m) {
            Image(systemName: model.output.isSame ? "checkmark" : RecordsAdjustmentRow.systemImage)
                .sansFont(.footnote, weight: .light)
                .foregroundStyle(model.output.isTyped ? Palette.accent : Palette.hint)
                .frame(width: Self.iconSize, height: Self.iconSize)

            outcomeText

            Spacer(minLength: 8)

            outcomeAmount
        }
        .padding(.horizontal, Spacing.l)
        .frame(minHeight: Self.outcomeHeight)
        .background(isReady ? Palette.faint : Color.clear, in: shape)
        .overlay {
            shape
                .strokeBorder(
                    isReady ? differenceColor.opacity(.muted) : Palette.outline,
                    style: StrokeStyle(lineWidth: 1, dash: isReady ? [] : [5, 4])
                )
        }
    }

    @ViewBuilder
    var outcomeText: some View {
        if model.output.canSave {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(RecordsAdjustmentRow.title)
                    .textFont(.subheadline)
                    .foregroundStyle(Palette.text)

                Text("今日の記録に追加")
                    .textFont(.caption2)
                    .foregroundStyle(Palette.subtext)
            }
            .lineLimit(1)
            .minimumScaleFactor(0.8)
        } else if model.output.isSame {
            Text("記録の残高と同じ")
                .textFont(.subheadline)
                .foregroundStyle(Palette.subtext)
        } else {
            blankBar(width: 96)
        }
    }

    @ViewBuilder
    var outcomeAmount: some View {
        if model.output.canSave {
            AmountText(
                model.output.difference,
                font: .size(.body, weight: .semibold),
                sign: .plus,
                color: differenceColor
            )
            .lineLimit(1)
            .minimumScaleFactor(0.5)
        } else if !model.output.isTyped {
            blankBar(width: 56)
        }
    }

    func blankBar(width: CGFloat) -> some View {
        Capsule()
            .fill(Palette.hint.opacity(.soft))
            .frame(width: width, height: Self.blankHeight)
    }
}

private extension AssetsAdjustmentSheet {
    static let slotSize: CGFloat = 44
    static let iconSize: CGFloat = 32
    static let fieldHeight: CGFloat = 52
    static let outcomeHeight: CGFloat = 60
    static let blankHeight: CGFloat = 10

    var differenceColor: Color {
        Palette.signed(model.output.difference, otherwise: Palette.accent)
    }
}
