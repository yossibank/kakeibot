import DesignSystem
import SwiftUI

struct WhatsNewHomeScene: View {
    let step: Step

    var body: some View {
        switch step {
        case .row:
            row
                .whatsNewTapped()

        case .add:
            tray

        case .reorder:
            cards
        }
    }
}

extension WhatsNewHomeScene {
    enum Step: Hashable, Sendable {
        case row
        case add
        case reorder
    }
}

private extension WhatsNewHomeScene {
    var row: some View {
        HStack(spacing: Spacing.s) {
            Image(systemName: "rectangle.grid.1x2")
                .foregroundStyle(Palette.accent)

            Text("ホームに出すもの")
                .foregroundStyle(Palette.text)

            Spacer(minLength: 4)

            Image(systemName: "chevron.right")
                .foregroundStyle(Palette.hint)
        }
        .textFont(.caption2, weight: .semibold)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .padding(.horizontal, Spacing.s)
        .frame(height: 40)
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
    }

    var tray: some View {
        VStack(spacing: 0) {
            ForEach(Self.hidden, id: \.self) { name in
                if name != Self.hidden.first {
                    Hairline()
                }

                HStack(spacing: Spacing.s) {
                    Text(name)
                        .foregroundStyle(Palette.text)

                    Spacer(minLength: 4)

                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(Palette.accent)
                }
                .textFont(.caption2, weight: .semibold)
                .lineLimit(1)
                .padding(.horizontal, Spacing.m)
                .frame(height: 34)
                .overlay(alignment: .bottomTrailing) {
                    if name == Self.hidden.first {
                        Image(systemName: "hand.tap.fill")
                            .font(.system(size: 22))
                            .foregroundStyle(Palette.accentStrong)
                            .shadow(color: Palette.shadow, radius: 3, y: 1)
                            .offset(x: -2, y: 16)
                    }
                }
            }
        }
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
    }

    var cards: some View {
        VStack(spacing: Spacing.xs) {
            ForEach(Self.shown, id: \.self) { name in
                let isLifted = name == Self.lifted

                miniCard(name)
                    .scaleEffect(isLifted ? 1.06 : 1)
                    .shadow(color: isLifted ? Palette.shadow : .clear, radius: 6, y: 3)
                    .rotationEffect(.degrees(isLifted ? -2 : 0))
                    .zIndex(isLifted ? 1 : 0)
            }
        }
        .padding(.horizontal, Spacing.m)
    }

    func miniCard(_ name: String) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text(name)
                .textFont(.caption2, weight: .semibold)
                .foregroundStyle(Palette.subtext)
                .lineLimit(1)

            Capsule()
                .fill(Palette.accent.opacity(.muted))
                .frame(width: 64, height: 4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.s)
        .card(cornerRadius: Radius.s)
    }
}

private extension WhatsNewHomeScene {
    static let hidden = ["ごほうび貯金", "口座の残高", "今週の支出"]
    static let shown = ["今月の予算", "ごほうび貯金", "今月の内訳"]
    static let lifted = "ごほうび貯金"
}
