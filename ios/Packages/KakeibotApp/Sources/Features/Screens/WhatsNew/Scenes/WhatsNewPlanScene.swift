import Core
import DesignSystem
import SwiftUI

struct WhatsNewPlanScene: View {
    let step: Step

    var body: some View {
        switch step {
        case .button:
            planButton
                .whatsNewTapped()

        case .list:
            WhatsNewMoveList(title: "予定の記録")

        case .tab:
            tabBar
                .whatsNewTapped()
        }
    }
}

extension WhatsNewPlanScene {
    enum Step: Hashable, Sendable {
        case tab
        case button
        case list
    }
}

private extension WhatsNewPlanScene {
    var tabBar: some View {
        HStack(spacing: Spacing.xs) {
            tab("ホーム", systemImage: "house", isSelected: false)
            tab("記録", systemImage: "calendar", isSelected: false)
            tab("資産", systemImage: "building.columns", isSelected: true)
        }
        .padding(Spacing.xs)
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
    }

    var planButton: some View {
        let shape = RoundedRectangle(cornerRadius: Radius.s)

        return VStack(alignment: .leading, spacing: Spacing.s) {
            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text("手持ち")
                    .textFont(size: .micro)
                    .foregroundStyle(Palette.subtext)

                AmountText(
                    WhatsNewMove.onHand,
                    font: .size(.caption, weight: .bold),
                    color: Palette.text
                )
            }

            VStack(alignment: .leading, spacing: Spacing.xxs) {
                Text("予定を含めると \(WhatsNewMove.samples.count) 件")
                    .textFont(size: .micro)
                    .foregroundStyle(Palette.subtext)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                AmountText(
                    WhatsNewMove.outlook,
                    font: .size(.caption, weight: .bold),
                    color: Palette.accentStrong
                )
            }
            .padding(.horizontal, Spacing.s)
            .frame(maxWidth: .infinity, alignment: .leading)
            .frame(height: 40)
            .background(Palette.faint, in: shape)
            .overlay {
                shape
                    .stroke(
                        Palette.accent.opacity(.muted),
                        style: StrokeStyle(lineWidth: 1, dash: [3, 3])
                    )
            }
        }
        .monospacedDigit()
        .padding(Spacing.s)
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
    }

    func tab(
        _ title: String,
        systemImage: String,
        isSelected: Bool
    ) -> some View {
        let color = isSelected ? Palette.accentStrong : Palette.hint
        let fill = isSelected ? Palette.lit.opacity(.subtle) : Color.clear

        return VStack(spacing: Spacing.xxs) {
            Image(systemName: systemImage)
                .textFont(size: .small, weight: .semibold)

            Text(title)
                .textFont(size: .micro, weight: .semibold)
        }
        .foregroundStyle(color)
        .frame(maxWidth: .infinity)
        .frame(height: 40)
        .background(fill, in: .rect(cornerRadius: Radius.s))
    }
}
