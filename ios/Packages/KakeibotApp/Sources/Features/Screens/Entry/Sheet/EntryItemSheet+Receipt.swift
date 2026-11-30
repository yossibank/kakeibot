import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntryItemSheet {
    var receipt: some View {
        VStack(spacing: 12) {
            receiptHeader

            EntryReceiptRule(style: .dashed)

            receiptLines

            if !isInputting {
                summary
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 28)
        .padding(.bottom, isInputting ? 20 : 28)
        .background {
            receiptShape
                .fill(Palette.paper)
                .shadow(color: Palette.shadow.opacity(0.6), radius: 12, y: 4)
        }
        .overlay {
            receiptShape
                .stroke(Palette.paperEdge, lineWidth: 1)
        }
    }
}

private extension EntryItemSheet {
    var receiptHeader: some View {
        VStack(spacing: 4) {
            TextField(
                "店名",
                text: Bindable(model.state).fields.store,
                prompt: Text("店名を入れる").foregroundStyle(Palette.hint)
            )
            .displayFont(style: .title3, weight: .bold)
            .foregroundStyle(Palette.text)
            .multilineTextAlignment(.center)
            .tint(Palette.accent)
            .submitLabel(.done)
            .focused($focus, equals: .store)

            Text(dateText)
                .textFont(.footnote)
                .monospacedDigit()
                .foregroundStyle(Palette.subtext)
        }
        .frame(maxWidth: .infinity)
    }

    var receiptLines: some View {
        VStack(spacing: 0) {
            ForEach(items.output.lines) { line in
                switch line {
                case let .item(index, item):
                    itemRow(item, at: index)
                        .id(line.id)
                        .transition(.move(edge: .top).combined(with: .opacity))

                case let .cancelled(removed):
                    cancelledRow(removed)
                        .transition(.opacity)

                case .live:
                    liveLine
                        .id(line.id)
                }
            }

            if !isInputting {
                writeInLine

                if items.output.isEmpty {
                    blankLine

                    blankLine
                }
            }
        }
    }

    var summary: some View {
        VStack(spacing: 12) {
            EntryReceiptRule(style: .dashed)

            summaryLine("小計", amount: model.output.itemTotals.subtotal)

            if !model.output.itemTotals.taxes.isEmpty {
                taxModeLine

                EntryReceiptTaxGrid(
                    taxes: model.output.itemTotals.taxes,
                    taxIncluded: model.state.items.taxIncluded
                )
            }

            if model.output.hasItemAdjustment {
                adjustmentLine

                if !model.output.suspectItemIndices.isEmpty {
                    suspectHint
                }
            }

            EntryReceiptRule(style: .double)

            receiptTotal

            if !items.output.isEmpty {
                receiptCount
            }
        }
    }

    var writeInLine: some View {
        Button {
            startAdding()
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "plus")
                    .sansFont(.caption, weight: .bold)
                    .foregroundStyle(Palette.paper)
                    .frame(width: 22, height: 22)
                    .background(Palette.accent, in: .circle)

                blankBar(width: Self.writeInNameWidth, color: Palette.accent.opacity(.soft))

                EntryReceiptLeader()

                blankBar(width: Self.blankAmountWidth, color: Palette.accent.opacity(.soft))
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 12)
            .background {
                RoundedRectangle(cornerRadius: corner.radius(8))
                    .strokeBorder(Palette.outline, style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .padding(.horizontal, -12)
        .padding(.top, 8)
    }

    var blankLine: some View {
        HStack(spacing: 12) {
            blankBar(width: Self.blankNameWidth, color: Palette.hint.opacity(.soft))

            EntryReceiptLeader()
                .opacity(Emphasis.medium.rawValue)

            blankBar(width: Self.blankAmountWidth, color: Palette.hint.opacity(.soft))
        }
        .padding(.vertical, 12)
    }

    var receiptTotal: some View {
        HStack(alignment: .firstTextBaseline) {
            Text("合計")
                .textFont(.subheadline, weight: .semibold)
                .foregroundStyle(Palette.text)

            Spacer()

            AmountText(
                model.output.amount,
                font: .size(.title, weight: .bold),
                color: Palette.accentStrong
            )
            .lineLimit(1)
            .minimumScaleFactor(0.5)
        }
    }

    var receiptCount: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("お買上点数")
                    .textFont(.caption)
                    .foregroundStyle(Palette.subtext)

                Spacer()

                Text("\(model.output.itemCount)点")
                    .textFont(.caption)
                    .monospacedDigit()
                    .foregroundStyle(Palette.subtext)
            }

            if items.output.marksReduced {
                Text("※ は軽減税率（8%）の品目")
                    .textFont(.caption2)
                    .foregroundStyle(Palette.subtext)
            }
        }
    }

    func blankBar(
        width: CGFloat,
        color: Color
    ) -> some View {
        Capsule()
            .fill(color)
            .frame(width: width, height: Self.blankHeight)
    }
}

private extension EntryItemSheet {
    static let writeInNameWidth: CGFloat = 88
    static let blankNameWidth: CGFloat = 110
    static let blankAmountWidth: CGFloat = 44
    static let blankHeight: CGFloat = 10
}
