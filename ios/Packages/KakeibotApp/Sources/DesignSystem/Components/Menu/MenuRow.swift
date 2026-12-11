import SwiftUI

public struct MenuRow: View {
    let title: String
    let note: String?
    let systemImage: String
    let isSelected: Bool
    let isDestructive: Bool
    let action: () -> Void

    public init(
        _ title: String,
        note: String? = nil,
        systemImage: String,
        isSelected: Bool = false,
        isDestructive: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.note = note
        self.systemImage = systemImage
        self.isSelected = isSelected
        self.isDestructive = isDestructive
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.m) {
                Image(systemName: systemImage)
                    .sansFont(.callout, weight: .light)
                    .foregroundStyle(iconColor)
                    .frame(width: 22)

                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(title)
                        .textFont(.subheadline)
                        .foregroundStyle(titleColor)

                    if let note {
                        Text(note)
                            .textFont(.caption2)
                            .foregroundStyle(Palette.subtext)
                    }
                }

                Spacer(minLength: 0)

                if isSelected {
                    Image(systemName: "checkmark")
                        .sansFont(.footnote, weight: .semibold)
                        .foregroundStyle(Palette.accent)
                }
            }
            .padding(.horizontal, Spacing.l)
            .frame(minHeight: 48)
            .background(selectionFill)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

private extension MenuRow {
    var iconColor: Color {
        isDestructive ? Palette.negative : Palette.accent
    }

    var titleColor: Color {
        switch (isDestructive, isSelected) {
        case (true, _): Palette.negative
        case (false, true): Palette.accentStrong
        case (false, false): Palette.text
        }
    }

    var selectionFill: Color {
        isSelected ? Palette.lit.opacity(.faint) : Color.clear
    }
}
