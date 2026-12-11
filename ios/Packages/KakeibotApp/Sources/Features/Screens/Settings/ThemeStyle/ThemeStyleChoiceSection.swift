import Core
import DesignSystem
import SwiftUI

struct ThemeStyleChoiceSection<Option: Hashable & Sendable, Sample: View>: View {
    @Environment(\.themeStyle.corner) private var corner

    let title: String
    let options: [Option]
    let selection: Option
    let columns: Int
    let label: (Option) -> String

    var isLocked: (Option) -> Bool = { _ in false }

    @ViewBuilder let sample: (Option) -> Sample

    let choose: (Option) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            SettingsSectionTitle(title)

            LazyVGrid(columns: gridColumns, spacing: Spacing.m) {
                ForEach(options, id: \.self) { option in
                    tile(option)
                }
            }
        }
    }
}

private extension ThemeStyleChoiceSection {
    func tile(_ option: Option) -> some View {
        let isSelected = option == selection
        let ring = isSelected ? Palette.accent : Palette.line
        let titleColor = isSelected ? Palette.accentStrong : Palette.subtext
        let ringWidth: CGFloat = isSelected ? 1.5 : 1
        let shape = RoundedRectangle(cornerRadius: corner.radius(Radius.l))

        return Button {
            choose(option)
        } label: {
            VStack(spacing: Spacing.s) {
                sample(option)

                HStack(spacing: Spacing.xs) {
                    Text(label(option))
                        .textFont(.caption2)
                        .foregroundStyle(titleColor)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)

                    if isLocked(option) {
                        ProMark()
                    }
                }
            }
            .frame(maxWidth: .infinity, minHeight: 48)
            .padding(Spacing.s)
            .background(Palette.panel, in: shape)
            .overlay {
                shape
                    .stroke(ring, lineWidth: ringWidth)
            }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
    }
}

private extension ThemeStyleChoiceSection {
    var gridColumns: [GridItem] {
        let count = min(options.count, columns)

        return Array(
            repeating: GridItem(.flexible(), spacing: Spacing.m),
            count: count
        )
    }
}
