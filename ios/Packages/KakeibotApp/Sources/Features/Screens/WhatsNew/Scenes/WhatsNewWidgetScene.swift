import Core
import DesignSystem
import SwiftUI

struct WhatsNewWidgetScene: View {
    let step: Step

    var body: some View {
        switch step {
        case .receipt:
            receipt

        case .tiles:
            widget
        }
    }
}

extension WhatsNewWidgetScene {
    enum Step: Hashable, Sendable {
        case tiles
        case receipt
    }
}

private extension WhatsNewWidgetScene {
    var widget: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("すぐ記録")
                .textFont(size: .micro)
                .tracking(1)
                .foregroundStyle(Palette.accent)

            Grid(horizontalSpacing: Spacing.xs, verticalSpacing: Spacing.xs) {
                GridRow {
                    tile(Self.tiles[0])
                    tile(Self.tiles[1])
                }

                GridRow {
                    tile(Self.tiles[2])
                    tile(Self.tiles[3])
                }
            }
        }
        .padding(Spacing.s)
        .card(cornerRadius: Radius.l)
        .padding(.horizontal, Spacing.xxs)
    }

    var receipt: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            Text("すぐ記録")
                .textFont(size: .caption)
                .tracking(1)
                .foregroundStyle(Palette.accent)

            Label("レシート", systemImage: "doc.text.viewfinder")
                .textFont(size: .caption, weight: .medium)
                .foregroundStyle(Palette.accent)
                .padding(.horizontal, Spacing.m)
                .padding(.vertical, Spacing.s)
                .overlay {
                    Capsule()
                        .strokeBorder(Palette.accent.opacity(.medium), lineWidth: 1)
                }
                .whatsNewTapped()
        }
        .padding(Spacing.m)
        .card(cornerRadius: Radius.l)
    }

    func tile(_ tile: WidgetGuideStage.Tile) -> some View {
        HStack(spacing: Spacing.xs) {
            IconTile(WidgetGuideStage.icon(tile.glyph, color: tile.color), size: 20)

            Text(tile.name)
                .textFont(size: .micro, weight: .medium)
                .foregroundStyle(Palette.accentStrong)
                .lineLimit(1)
                .minimumScaleFactor(0.5)

            Spacer(minLength: 0)
        }
        .padding(Spacing.xs)
        .frame(height: 40)
        .templateCardBackground(cornerRadius: 8, shadowRadius: 2)
    }
}

private extension WhatsNewWidgetScene {
    static let tiles = Array(WidgetGuideStage.tiles[1...4])
}
