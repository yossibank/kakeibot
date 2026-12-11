import DesignSystem
import SwiftUI

struct WhatsNewIconScene: View {
    let step: Step

    var body: some View {
        switch step {
        case .button:
            iconButton
                .whatsNewTapped()

        case .grid:
            grid(Self.symbols, emojis: Self.emojis)

        case .added:
            grid(Self.addedSymbols, emojis: [])

        case .row:
            row
                .whatsNewTapped()
        }
    }
}

extension WhatsNewIconScene {
    enum Step: Hashable, Sendable {
        case row
        case button
        case grid
        case added
    }
}

private extension WhatsNewIconScene {
    var row: some View {
        HStack(spacing: Spacing.s) {
            Image(systemName: "tag")
                .foregroundStyle(Palette.accent)

            Text("カテゴリ")
                .foregroundStyle(Palette.text)

            Spacer(minLength: 4)

            Image(systemName: "chevron.right")
                .foregroundStyle(Palette.hint)
        }
        .textFont(size: .caption, weight: .semibold)
        .padding(.horizontal, Spacing.m)
        .frame(height: 40)
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
    }

    var iconButton: some View {
        Image(systemName: "fork.knife")
            .font(.system(size: 30))
            .foregroundStyle(Palette.accent)
            .frame(width: 64, height: 64)
            .background(Palette.lit.opacity(.subtle), in: .rect(cornerRadius: Radius.l))
    }

    func grid(
        _ symbols: [[String]],
        emojis: [String]
    ) -> some View {
        VStack(spacing: Spacing.s) {
            ForEach(symbols, id: \.self) { row in
                HStack(spacing: Spacing.s) {
                    ForEach(row, id: \.self) { symbol in
                        Image(systemName: symbol)
                            .font(.system(size: 18))
                            .foregroundStyle(Palette.accentStrong)
                            .frame(width: 32, height: 32)
                    }
                }
            }

            if !emojis.isEmpty {
                HStack(spacing: Spacing.xs) {
                    ForEach(emojis, id: \.self) { emoji in
                        Text(emoji)
                            .font(.system(size: 18))
                            .frame(width: 26, height: 26)
                    }
                }
            }
        }
        .padding(Spacing.s)
        .card(cornerRadius: Radius.m)
    }
}

private extension WhatsNewIconScene {
    static let emojis = ["🍚", "🍗", "🌮", "🍲"]

    static let symbols = [
        ["figure.climbing", "film.stack", "dryer"],
        ["giftcard", "play.rectangle", "figure.bowling"]
    ]

    static let addedSymbols = [
        ["pizza.slice", "headphones.over.ear", "applewatch"],
        ["lungs", "pill", "medical.thermometer"],
        ["yensign.building.classical", "receipt", "bitcoinsign"]
    ]
}
