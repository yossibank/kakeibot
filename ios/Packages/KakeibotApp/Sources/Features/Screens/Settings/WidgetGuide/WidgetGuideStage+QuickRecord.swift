import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension WidgetGuideStage {
    var quickRecordLarge: some View {
        VStack(spacing: Spacing.xs) {
            quickRecordHeader

            Grid(horizontalSpacing: Spacing.s, verticalSpacing: Spacing.s) {
                ForEach(0..<3, id: \.self) { row in
                    GridRow {
                        tile(Self.tiles[row * 2], isLarge: true)
                        tile(Self.tiles[row * 2 + 1], isLarge: true)
                    }
                }
            }

            Rectangle()
                .fill(Palette.line)
                .frame(height: 1)
                .frame(height: 17)

            VStack(alignment: .leading, spacing: Spacing.s) {
                HStack(alignment: .firstTextBaseline) {
                    Text("今日の記録 3 件")
                        .textFont(size: .micro)
                        .tracking(1)
                        .foregroundStyle(Palette.accent)

                    Spacer(minLength: 4)

                    Text("ほか 1 件")
                        .textFont(size: .micro)
                        .foregroundStyle(Palette.subtext)
                }
                .frame(height: 14)

                ForEach(Self.records, id: \.self) { record in
                    recordRow(record)
                        .frame(height: 30)
                }
            }
        }
        .padding(.horizontal, Spacing.l)
        .padding(.top, Spacing.m)
        .padding(.bottom, Spacing.l)
        .frame(height: Self.largeHeight)
        .card(cornerRadius: Self.widgetRadius)
    }

    var quickRecordHeader: some View {
        HStack(spacing: Spacing.s) {
            Text("すぐ記録")
                .textFont(size: .caption)
                .tracking(1)
                .foregroundStyle(Palette.accent)

            Label("レシート", systemImage: "doc.text.viewfinder")
                .textFont(size: .micro, weight: .medium)
                .foregroundStyle(Palette.accent)
                .lineLimit(1)
                .fixedSize()
                .padding(.horizontal, Spacing.s)
                .padding(.vertical, Spacing.xs)
                .overlay {
                    Capsule()
                        .strokeBorder(Palette.accent.opacity(.medium), lineWidth: 1)
                }

            Spacer(minLength: 4)

            Text("今日の支出 \(Yen.text(FeatureArtSample.todayExpense))")
                .textFont(size: .caption)
                .monospacedDigit()
                .foregroundStyle(Palette.subtext)
        }
        .frame(height: 32)
    }

    var quickRecord: some View {
        VStack(spacing: Spacing.xs) {
            quickRecordHeader

            Grid(horizontalSpacing: Spacing.s, verticalSpacing: Spacing.s) {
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
        .padding(.horizontal, Spacing.l)
        .padding(.top, Spacing.m)
        .padding(.bottom, Spacing.l)
        .frame(height: Self.widgetHeight)
        .card(cornerRadius: Self.widgetRadius)
    }

    func row(
        _ title: String,
        amount: Int
    ) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .textFont(size: .caption)
                .foregroundStyle(Palette.subtext)

            Spacer(minLength: 6)

            AmountText(amount, font: .size(.small, weight: .medium), color: Palette.text)
        }
    }

    func app(_ symbol: String) -> some View {
        Image(systemName: symbol)
            .font(.system(size: 24))
            .foregroundStyle(Palette.accent)
            .frame(width: Self.appSize, height: Self.appSize)
            .background(Palette.card.opacity(0.8), in: .rect(cornerRadius: Radius.l))
    }
}

private extension WidgetGuideStage {
    func recordRow(_ record: Record) -> some View {
        HStack(spacing: Spacing.s) {
            IconTile(Self.icon(record.glyph, color: record.color), size: 24)

            VStack(alignment: .leading, spacing: 1) {
                Text(record.title)
                    .textFont(size: .caption, weight: .medium)
                    .foregroundStyle(Palette.text)

                Text(record.detail)
                    .textFont(size: .micro)
                    .foregroundStyle(Palette.subtext)
            }

            Spacer(minLength: 8)

            AmountText(record.amount, type: .expense, font: .size(.small, weight: .medium))
        }
    }

    func tile(
        _ tile: Tile,
        isLarge: Bool = false
    ) -> some View {
        HStack(spacing: Spacing.s) {
            IconTile(Self.icon(tile.glyph, color: tile.color), size: isLarge ? 30 : 26)

            VStack(alignment: .leading, spacing: 1) {
                Text(tile.name)
                    .textFont(size: .caption, weight: .medium)
                    .foregroundStyle(Palette.accentStrong)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                if isLarge {
                    Text(tile.detail)
                        .textFont(size: .micro)
                        .foregroundStyle(Palette.subtext)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }

                if let amount = tile.amount {
                    AmountText(
                        amount,
                        font: .size(.body, weight: .medium),
                        color: Palette.accentStrong
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                } else {
                    Text("毎回入れる")
                        .textFont(size: .micro)
                        .foregroundStyle(Palette.hint)
                }
            }

            Spacer(minLength: 0)

            if tile.amount == nil {
                EditBadge(size: Self.markSize)
            } else {
                Image(systemName: "plus")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Palette.backgroundTop)
                    .frame(width: Self.markSize, height: Self.markSize)
                    .background(Palette.accent, in: Circle())
            }
        }
        .padding(Spacing.s)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .templateCardBackground(cornerRadius: Self.tileRadius, shadowRadius: 4)
    }
}
