import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntryItemSheet {
    var receipt: some View {
        VStack(spacing: Spacing.m) {
            storeHeader

            receiptLines

            if items.output.showsBreakdown {
                breakdown
            }

            EntryReceiptRule(style: .double)

            totalLine
        }
        .padding(.horizontal, Spacing.xl)
        .padding(.vertical, Spacing.xxl)
        .background {
            receiptShape
                .fill(Palette.paper)
                .shadow(color: Palette.shadow.opacity(.medium), radius: 12, y: 4)
        }
        .overlay {
            receiptShape
                .stroke(Palette.paperEdge, lineWidth: 1)
        }
    }
}

private extension EntryItemSheet {
    var storeHeader: some View {
        VStack(spacing: Spacing.s) {
            TextField(
                "店名",
                text: Bindable(model.state).fields.store,
                prompt: Text("店名を入れる").foregroundStyle(Palette.hint)
            )
            .displayFont(style: .title2, weight: .bold)
            .foregroundStyle(Palette.text)
            .multilineTextAlignment(.center)
            .tint(Palette.accent)
            .submitLabel(.done)
            .focused($focus, equals: .store)
            .padding(.vertical, Spacing.xs)
            .padding(.horizontal, Self.storeInset)
            .overlay(alignment: .trailing) {
                Image(systemName: "pencil")
                    .sansFont(.small, weight: .semibold)
                    .foregroundStyle(Palette.accent)
                    .padding(.trailing, Spacing.m)
                    .allowsHitTesting(false)
            }
            .background {
                if model.state.fields.store.isEmpty {
                    RoundedRectangle(cornerRadius: corner.radius(Radius.s))
                        .strokeBorder(
                            Palette.outline,
                            style: StrokeStyle(lineWidth: 1, dash: [5, 4])
                        )
                }
            }

            HStack(spacing: Spacing.m) {
                hairline

                Text(dateText)
                    .textFont(.caption, weight: .medium)
                    .tracking(1)
                    .monospacedDigit()
                    .foregroundStyle(Palette.accent)
                    .fixedSize()

                hairline
            }
        }
    }

    var hairline: some View {
        Rectangle()
            .fill(Palette.outline)
            .frame(height: 1)
    }

    var totalLine: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
            Text("合計")
                .displayFont(style: .subheadline, weight: .bold)
                .tracking(4)
                .foregroundStyle(Palette.text)

            Text("\(isInputting ? items.output.liveCount : model.output.itemCount)点")
                .textFont(.caption2, weight: .semibold)
                .monospacedDigit()
                .contentTransition(.numericText())
                .foregroundStyle(Palette.accentStrong)
                .padding(.horizontal, Spacing.s)
                .padding(.vertical, Spacing.xxs)
                .background(Palette.lit.opacity(.subtle), in: .capsule)

            if !isInputting, !model.output.hasItemAdjustment {
                breakdownToggle
            }

            Spacer(minLength: 8)

            AmountText(
                isInputting ? items.output.liveTotal : model.output.amount,
                font: .size(.title, weight: .bold),
                color: Palette.accentStrong
            )
            .lineLimit(1)
            .minimumScaleFactor(0.5)
            .contentTransition(.numericText())
        }
        .animation(.snappy, value: items.output.liveTotal)
    }

    var breakdownToggle: some View {
        Button {
            withAnimation(.snappy) {
                items.toggleBreakdown()
            }
        } label: {
            HStack(spacing: Spacing.xxs) {
                Text("内訳")

                Image(systemName: "chevron.down")
                    .rotationEffect(.degrees(items.state.presented.isBreakdownOpen ? 180 : 0))
            }
            .textFont(.caption2)
            .foregroundStyle(Palette.accent)
            .tapArea(12)
        }
        .buttonStyle(.plain)
    }
}

private extension EntryItemSheet {
    static let storeInset: CGFloat = 36
}
