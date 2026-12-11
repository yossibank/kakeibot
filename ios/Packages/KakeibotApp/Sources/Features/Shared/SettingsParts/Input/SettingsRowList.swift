import Core
import DesignSystem
import SwiftUI

struct SettingsRowList<Panel: Hashable>: View {
    @Environment(\.themeStyle.displayFont) private var themeFont
    @Environment(\.themeStyle.textFont) private var textFont
    @Environment(\.themeStyle.textSize.scale) private var textScale
    @Environment(\.themeStyle.corner) private var corner

    let items: [Item]
    let onOpen: (Panel) -> Void

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.offset) { index, item in
                rowButton(item)
                    .overlay(alignment: .top) {
                        if index > 0 {
                            Hairline(thickness: 1)
                        }
                    }
            }
        }
        .background(SettingsTileStyle.cardFill.opacity(0.7), in: shape)
        .overlay {
            shape
                .stroke(Palette.accent.opacity(.soft), lineWidth: 1)
        }
    }
}

extension SettingsRowList {
    struct Item {
        let panel: Panel
        let systemImage: String
        let title: String
        let value: String
        let detail: String?
        let isEmpty: Bool
        let isAmount: Bool

        init(
            panel: Panel,
            systemImage: String,
            title: String,
            value: String,
            detail: String? = nil,
            isEmpty: Bool,
            isAmount: Bool = false
        ) {
            self.panel = panel
            self.systemImage = systemImage
            self.title = title
            self.value = value
            self.detail = detail
            self.isEmpty = isEmpty
            self.isAmount = isAmount
        }
    }
}

private extension SettingsRowList {
    func rowButton(_ item: Item) -> some View {
        let isAmount = item.isAmount && !item.isEmpty
        let amountFont = Font.themed(.title3, in: themeFont, scale: textScale)
        let textFont = Font.themed(.subheadline, in: textFont, scale: textScale)
        let font = isAmount ? amountFont : textFont
        let color = item.isEmpty ? Palette.hint : Palette.accentStrong

        return Button {
            onOpen(item.panel)
        } label: {
            VStack(alignment: .trailing, spacing: Spacing.xxs) {
                HStack(spacing: Spacing.m) {
                    Image(systemName: item.systemImage)
                        .sansFont(.footnote)
                        .foregroundStyle(Palette.accent)
                        .frame(width: 28, height: 28)
                        .background(Palette.lit.opacity(.subtle), in: Circle())

                    Text(item.title)
                        .textFont(.subheadline)
                        .foregroundStyle(Palette.subtext)

                    Spacer(minLength: 12)

                    Text(item.value)
                        .font(font)
                        .foregroundStyle(color)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)

                    if item.isAmount {
                        EditBadge(size: Self.markWidth)
                    } else {
                        Image(systemName: "chevron.right")
                            .sansFont(.footnote)
                            .foregroundStyle(Palette.accent.opacity(.medium))
                    }
                }

                if let detail = item.detail {
                    Text(detail)
                        .textFont(.caption2)
                        .monospacedDigit()
                        .foregroundStyle(Palette.accent)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .padding(.trailing, Self.markWidth + 12)
                }
            }
            .padding(.horizontal, Spacing.l)
            .padding(.vertical, Spacing.m)
            .frame(minHeight: 52)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

private extension SettingsRowList {
    static var markWidth: CGFloat {
        16
    }

    var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: corner.radius(Radius.xl))
    }
}
