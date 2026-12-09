import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntrySheet {
    static let legendInset: CGFloat = 24
    static let legendSpace: CGFloat = 8

    var deckLegend: some View {
        legendSlot(legendText)
    }

    var legendGap: some View {
        legendSlot(legendText.background(.black))
    }

    @ViewBuilder
    var legendText: some View {
        if !voice.output.isActive || deck != .amount {
            Text(model.output.deckTitle)
                .textFont(.caption, weight: .bold)
                .foregroundStyle(Palette.accent)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, Spacing.xxs)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    func legendSlot(_ content: some View) -> some View {
        content
            .frame(height: 0)
            .padding(.leading, Self.legendInset)
            .allowsHitTesting(false)
    }
}
