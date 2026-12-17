import Core
import DesignSystem
import SwiftUI

struct WhatsNewFreshScene: View {
    let step: Step

    var body: some View {
        switch step {
        case .tab:
            tabBar

        case .badge:
            rows
        }
    }
}

extension WhatsNewFreshScene {
    enum Step: Hashable, Sendable {
        case tab
        case badge
    }
}

private extension WhatsNewFreshScene {
    struct Tab: Hashable {
        let systemImage: String
        let name: String
    }
}

private extension WhatsNewFreshScene {
    var tabBar: some View {
        HStack(spacing: 0) {
            ForEach(Self.tabs, id: \.self) { tab in
                let isRecords = tab == Self.tabs[1]

                VStack(spacing: Spacing.xxs) {
                    Image(systemName: tab.systemImage)
                        .font(.system(size: 16))

                    Text(tab.name)
                        .textFont(.caption2, weight: .semibold)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                }
                .foregroundStyle(isRecords ? Palette.accentStrong : Palette.hint)
                .frame(maxWidth: .infinity)
                .overlay(alignment: .bottomTrailing) {
                    if isRecords {
                        Image(systemName: "hand.tap.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(Palette.accentStrong)
                            .shadow(color: Palette.shadow, radius: 3, y: 1)
                            .offset(x: 4, y: 22)
                    }
                }
            }
        }
        .padding(.vertical, Spacing.s)
        .card(cornerRadius: Radius.xl)
        .padding(.horizontal, Spacing.xxs)
    }

    var rows: some View {
        VStack(spacing: 0) {
            EntryRow(
                icon: Self.icon(.cafe, color: "#E07A5F"),
                title: "コーヒー",
                detail: "カフェ",
                amount: 450,
                type: .expense,
                isFresh: true
            )
            .freshGlow(true)

            EntryRow(
                icon: Self.icon(.transit, color: "#3D5A80"),
                title: "電車",
                detail: "交通",
                amount: 220,
                type: .expense
            )
        }
        .padding(.horizontal, Spacing.m)
        .padding(.vertical, Spacing.xs)
        .card(cornerRadius: Radius.l)
        .frame(width: Self.rowsWidth)
        .scaleEffect(Self.rowsScale)
    }
}

private extension WhatsNewFreshScene {
    static let rowsWidth: CGFloat = 220
    static let rowsScale: CGFloat = 0.6

    static let tabs = [
        Tab(systemImage: "house", name: "ホーム"),
        Tab(systemImage: "calendar", name: "記録"),
        Tab(systemImage: "chart.pie", name: "振り返り"),
        Tab(systemImage: "building.columns", name: "資産")
    ]

    static func icon(
        _ glyph: Icon.Glyph,
        color: String
    ) -> Icon {
        Icon(
            emoji: nil,
            text: nil,
            glyph: glyph,
            color: color,
            createdAt: .distantPast,
            updatedAt: .distantPast
        )
    }
}
