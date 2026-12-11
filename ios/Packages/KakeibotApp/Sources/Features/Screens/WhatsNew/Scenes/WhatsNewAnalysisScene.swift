import DesignSystem
import SwiftUI

struct WhatsNewAnalysisScene: View {
    let step: Step

    var body: some View {
        switch step {
        case .reason:
            reason

        case .summary:
            summary

        case .toggle:
            displaySwitch
                .whatsNewTapped()
        }
    }
}

extension WhatsNewAnalysisScene {
    enum Step: Hashable, Sendable {
        case toggle
        case reason
        case summary
    }
}

private extension WhatsNewAnalysisScene {
    struct Metric {
        let title: String
        let previous: CGFloat
        let current: CGFloat
        let isUp: Bool
    }
}

private extension WhatsNewAnalysisScene {
    var displaySwitch: some View {
        HStack(spacing: Spacing.xs) {
            segment("グラフ", systemImage: "chart.pie", isSelected: false)
            segment("分析", systemImage: "sparkles", isSelected: true)
        }
        .padding(Spacing.xs)
        .background(Palette.lit.opacity(.faint), in: .rect(cornerRadius: Radius.m))
        .padding(Spacing.xs)
        .background(Palette.card, in: .rect(cornerRadius: Radius.l))
        .overlay {
            RoundedRectangle(cornerRadius: Radius.l)
                .strokeBorder(Palette.accent.opacity(.medium))
        }
        .padding(.horizontal, Spacing.xs)
    }

    var reason: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            Text("いちばん増えたカテゴリ")
                .textFont(size: .micro)
                .foregroundStyle(Palette.subtext)

            HStack(alignment: .firstTextBaseline) {
                Text("食費")
                    .textFont(size: .small, weight: .bold)
                    .foregroundStyle(Palette.text)

                Spacer(minLength: 4)

                Text("+18%")
                    .displayFont(.headline, weight: .bold)
                    .foregroundStyle(Palette.increase)
            }

            HStack(alignment: .bottom, spacing: Spacing.m) {
                ForEach(Self.metrics, id: \.title) { metric in
                    bars(metric)
                }
            }
        }
        .monospacedDigit()
        .padding(Spacing.s)
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
    }

    var summary: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            HStack(spacing: Spacing.xs) {
                Image(systemName: "sparkle")
                    .textFont(size: .micro, weight: .bold)
                    .foregroundStyle(Palette.backgroundBottom)
                    .frame(width: 18, height: 18)
                    .background(Palette.gold, in: Circle())

                Text("AI のまとめ")
                    .textFont(size: .micro, weight: .bold)
                    .tracking(1)
                    .foregroundStyle(Palette.accent)
            }

            Text("外食の回数が増えて、食費が先月より多くなりました")
                .textFont(size: .caption, weight: .semibold)
                .foregroundStyle(Palette.text)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(Spacing.s)
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
    }

    func segment(
        _ title: String,
        systemImage: String,
        isSelected: Bool
    ) -> some View {
        HStack(spacing: Spacing.xxs) {
            Image(systemName: systemImage)

            Text(title)
        }
        .textFont(size: .caption, weight: .bold)
        .foregroundStyle(isSelected ? Palette.backgroundBottom : Palette.subtext)
        .frame(maxWidth: .infinity)
        .frame(height: 32)
        .background {
            if isSelected {
                RoundedRectangle(cornerRadius: Radius.s)
                    .fill(Palette.gold)
            }
        }
    }

    func bars(_ metric: Metric) -> some View {
        let fill = metric.isUp ? AnyShapeStyle(Palette.increase) : AnyShapeStyle(Palette.gold)

        return VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack(alignment: .bottom, spacing: Spacing.xs) {
                RoundedRectangle(cornerRadius: 2)
                    .fill(Palette.lit.opacity(.soft))
                    .frame(width: 12, height: 28 * metric.previous)

                RoundedRectangle(cornerRadius: 2)
                    .fill(fill)
                    .frame(width: 12, height: 28 * metric.current)
            }
            .frame(height: 28, alignment: .bottom)

            Text(metric.title)
                .textFont(size: .micro)
                .foregroundStyle(Palette.subtext)
        }
    }
}

private extension WhatsNewAnalysisScene {
    static let metrics = [
        Metric(title: "回数", previous: 0.6, current: 1, isUp: true),
        Metric(title: "1 回", previous: 0.9, current: 0.85, isUp: false)
    ]
}
