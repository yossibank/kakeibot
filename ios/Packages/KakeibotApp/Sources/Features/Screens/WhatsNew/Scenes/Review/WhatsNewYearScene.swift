import DesignSystem
import SwiftUI

struct WhatsNewYearScene: View {
    let step: Step

    var body: some View {
        switch step {
        case .pattern:
            card(rows: Self.pattern)

        case .share:
            VStack(spacing: Spacing.s) {
                card(rows: Array(Self.pattern.prefix(3)))

                Label("画像で共有", systemImage: "square.and.arrow.up")
                    .textFont(.caption2, weight: .bold)
                    .foregroundStyle(Palette.accent)
                    .frame(maxWidth: .infinity)
                    .frame(height: 28)
                    .background(Palette.lit.opacity(.faint), in: .rect(cornerRadius: Radius.m))
                    .padding(.horizontal, Spacing.l)
                    .whatsNewTapped()
                    .padding(.trailing, Spacing.s)
            }
            .offset(y: -8)
        }
    }
}

extension WhatsNewYearScene {
    enum Step: Hashable, Sendable {
        case pattern
        case share
    }
}

private extension WhatsNewYearScene {
    enum Day: Hashable {
        case empty
        case recorded(Emphasis)
        case longest
    }
}

private extension WhatsNewYearScene {
    func card(rows: [[Day]]) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
                Text("312 日")
                    .displayFont(.callout, weight: .bold)
                    .monospacedDigit()
                    .foregroundStyle(Palette.accentStrong)

                Text("記録しました")
                    .textFont(.caption2)
                    .foregroundStyle(Palette.subtext)
            }
            .fixedSize()

            VStack(spacing: Self.gap) {
                ForEach(Array(rows.enumerated()), id: \.offset) { _, days in
                    HStack(spacing: Self.gap) {
                        ForEach(Array(days.enumerated()), id: \.offset) { _, day in
                            cell(day)
                        }
                    }
                }
            }
        }
        .padding(Spacing.s)
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
    }

    func cell(_ day: Day) -> some View {
        RoundedRectangle(cornerRadius: 2)
            .fill(fill(day))
            .frame(maxWidth: .infinity)
            .frame(height: Self.cellHeight)
            .shadow(
                color: day == .longest ? Palette.accentStrong.opacity(.medium) : .clear,
                radius: 2
            )
            .overlay {
                if day == .empty {
                    Circle()
                        .fill(Palette.accent.opacity(.medium))
                        .frame(width: 2, height: 2)
                }
            }
    }
}

private extension WhatsNewYearScene {
    static let gap: CGFloat = 2
    static let cellHeight: CGFloat = 10

    static let pattern: [[Day]] = [
        days("12.123.12312"),
        days("1.12312.1231"),
        days(".12*********"),
        days("*****.12.123"),
        days("123.1231.123"),
        days("12312.123.12")
    ]

    static func days(_ text: String) -> [Day] {
        text.map { mark in
            switch mark {
            case "*": .longest
            case "1": .recorded(.muted)
            case "2": .recorded(.medium)
            case "3": .recorded(.strong)
            default: .empty
            }
        }
    }

    func fill(_ day: Day) -> Color {
        switch day {
        case .empty: .clear
        case let .recorded(emphasis): Palette.goldShade.opacity(emphasis)
        case .longest: Palette.accentStrong
        }
    }
}
