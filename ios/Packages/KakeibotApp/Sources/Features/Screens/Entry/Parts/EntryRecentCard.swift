import Core
import DesignSystem
import SwiftUI

struct EntryRecentCard<Mark: View>: View {
    @Environment(\.themeStyle.corner) private var corner

    let title: String
    let amount: Int?
    let detail: String
    let isPinned: Bool
    let onUse: () -> Void

    @ViewBuilder let mark: Mark

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: corner.radius(Radius.l))

        Button(action: onUse) {
            CappedWidthLayout(maxWidth: Self.maxWidth) {
                HStack(spacing: Spacing.s) {
                    mark

                    VStack(alignment: .leading, spacing: Spacing.xxs) {
                        HStack(spacing: Spacing.xs) {
                            if isPinned {
                                Image(systemName: "pin.fill")
                                    .sansFont(.caption2, weight: .bold)
                                    .foregroundStyle(Palette.accent)
                            }

                            Text(title)
                                .textFont(.caption, weight: .bold)
                                .foregroundStyle(Palette.text)
                                .lineLimit(1)
                                .minimumScaleFactor(0.8)
                        }

                        HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
                            Text(detail)
                                .textFont(.caption2)
                                .foregroundStyle(Palette.subtext)
                                .lineLimit(1)
                                .minimumScaleFactor(0.85)

                            Spacer(minLength: 0)

                            amountLabel
                        }
                    }
                }
                .padding(.leading, Spacing.s)
                .padding(.trailing, Spacing.m)
                .frame(height: Self.height, alignment: .leading)
            }
            .background(Palette.card, in: shape)
            .overlay {
                shape
                    .strokeBorder(Palette.accent.opacity(.soft), lineWidth: 1)
            }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
    }
}

private extension EntryRecentCard {
    @ViewBuilder
    var amountLabel: some View {
        if let amount {
            AmountText(amount, font: .size(.footnote))
                .foregroundStyle(Palette.accentStrong)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .layoutPriority(1)
        } else {
            Text("毎回入れる")
                .textFont(.caption2, weight: .semibold)
                .foregroundStyle(Palette.hint)
                .fixedSize()
        }
    }
}

private extension EntryRecentCard {
    static var maxWidth: CGFloat {
        240
    }

    static var height: CGFloat {
        48
    }
}
