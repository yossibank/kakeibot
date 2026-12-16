import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct HomeSectionHiddenRow<Card: View>: View {
    @Environment(\.themeStyle.corner) private var corner

    let section: HomeSection
    let badgeSize: CGFloat
    let onShow: () -> Void

    @ViewBuilder let card: (CGFloat) -> Card

    var body: some View {
        HStack(spacing: Spacing.m) {
            thumbnail

            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text(section.title)
                    .textFont(.subheadline)
                    .foregroundStyle(Palette.text)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)

                Text(section.detail)
                    .textFont(.caption)
                    .foregroundStyle(Palette.subtext)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)

            Button(action: onShow) {
                Image(systemName: "plus")
                    .sansFont(.footnote, weight: .bold)
                    .foregroundStyle(Palette.panel)
                    .frame(width: badgeSize, height: badgeSize)
                    .background(Palette.accent, in: .circle)
            }
            .buttonStyle(.plain)
            .tapArea(Spacing.m)
        }
        .padding(.horizontal, Spacing.l)
        .padding(.vertical, Spacing.m)
    }
}

private extension HomeSectionHiddenRow {
    var thumbnail: some View {
        let shape = RoundedRectangle(cornerRadius: corner.radius(Radius.s))

        return card(Self.scale)
            .padding(Spacing.xs)
            .frame(width: Self.size.width, height: Self.size.height, alignment: .top)
            .background(Palette.background)
            .clipShape(shape)
            .overlay {
                shape
                    .strokeBorder(Palette.outline, lineWidth: 0.8)
            }
            .shadow(color: Palette.softShadow, radius: 4, y: 2)
    }
}

private extension HomeSectionHiddenRow {
    static var size: CGSize {
        CGSize(width: 84, height: 60)
    }

    static var scale: CGFloat {
        0.22
    }
}
