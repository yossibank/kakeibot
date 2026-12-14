import DesignSystem
import SwiftUI

struct WhatsNewPeriodScene: View {
    let step: Step

    var body: some View {
        switch step {
        case .month:
            picker(selected: "月")
                .whatsNewTapped()

        case .year:
            VStack(spacing: Spacing.m) {
                picker(selected: "年")

                banner
                    .whatsNewTapped()
            }
        }
    }
}

extension WhatsNewPeriodScene {
    enum Step: Hashable, Sendable {
        case month
        case year
    }
}

private extension WhatsNewPeriodScene {
    var banner: some View {
        HStack(spacing: Spacing.s) {
            Image(systemName: "chart.bar.xaxis")
                .textFont(.caption, weight: .semibold)
                .foregroundStyle(Palette.accent)
                .frame(width: 24, height: 24)
                .background(Palette.lit.opacity(.subtle), in: .rect(cornerRadius: Radius.s))

            VStack(alignment: .leading, spacing: 0) {
                Text("途中経過")
                    .textFont(.caption2, weight: .bold)
                    .foregroundStyle(Palette.accent)

                Text("2026年")
                    .displayFont(.caption, weight: .bold)
                    .foregroundStyle(Palette.text)
            }
            .fixedSize()

            Spacer(minLength: 0)
        }
        .padding(Spacing.s)
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
    }

    func picker(selected: String) -> some View {
        HStack(spacing: 0) {
            ForEach(Self.titles, id: \.self) { title in
                segment(title, isSelected: title == selected)
            }
        }
        .padding(Spacing.xs)
        .background(Palette.card, in: .capsule)
        .overlay {
            Capsule()
                .strokeBorder(Palette.accent.opacity(.medium))
        }
        .padding(.horizontal, Spacing.xs)
    }

    func segment(
        _ title: String,
        isSelected: Bool
    ) -> some View {
        Text(title)
            .textFont(.footnote, weight: .bold)
            .foregroundStyle(isSelected ? Palette.backgroundBottom : Palette.subtext)
            .frame(maxWidth: .infinity)
            .frame(height: 28)
            .background {
                if isSelected {
                    Capsule()
                        .fill(Palette.gold)
                }
            }
    }
}

private extension WhatsNewPeriodScene {
    static let titles = ["週", "月", "年"]
}
