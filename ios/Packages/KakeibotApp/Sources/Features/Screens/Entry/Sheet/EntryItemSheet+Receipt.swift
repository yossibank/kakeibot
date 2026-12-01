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

            if isInputting {
                runningTotal
            } else {
                summary
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 28)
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
            .padding(.vertical, 4)
            .padding(.horizontal, Self.storeInset)
            .overlay(alignment: .trailing) {
                Image(systemName: "pencil")
                    .sansFont(.small, weight: .semibold)
                    .foregroundStyle(Palette.accent)
                    .padding(.trailing, 12)
                    .allowsHitTesting(false)
            }
            .background {
                if model.state.fields.store.isEmpty {
                    RoundedRectangle(cornerRadius: corner.radius(8))
                        .strokeBorder(
                            Palette.outline,
                            style: StrokeStyle(lineWidth: 1, dash: [5, 4])
                        )
                }
            }
            .padding(.horizontal, -12)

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

    var runningTotal: some View {
        VStack(spacing: 12) {
            EntryReceiptRule(style: .dashed)

            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text("合計")
                    .textFont(.subheadline, weight: .semibold)
                    .foregroundStyle(Palette.text)

                Text("\(items.output.liveCount)点")
                    .textFont(.caption)
                    .monospacedDigit()
                    .foregroundStyle(Palette.subtext)

                Spacer()

                AmountText(
                    items.output.liveTotal,
                    font: .size(.headline, weight: .bold),
                    color: Palette.accentStrong
                )
                .lineLimit(1)
                .minimumScaleFactor(0.5)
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
                    .frame(width: Self.markSize, height: Self.markSize)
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
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.frame(in: .named(Self.receiptSpace)).maxY
        } action: { bottom in
            layout.writeInBottom = bottom
        }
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
    static let storeInset: CGFloat = 36
    static let writeInNameWidth: CGFloat = 88
    static let blankNameWidth: CGFloat = 110
    static let blankAmountWidth: CGFloat = 44
    static let blankHeight: CGFloat = 10
}
