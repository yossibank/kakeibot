import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntrySlip {
    @ViewBuilder
    var categoryMark: some View {
        if let category = shownCategory {
            iconMark(model.output.icon(for: category))
        } else {
            symbolMark("square.grid.2x2")
        }
    }

    @ViewBuilder
    var walletMark: some View {
        if let wallet = model.output.payment.wallet(model.state.payment.walletId) {
            iconMark(model.output.payment.icon(for: wallet))
        } else {
            symbolMark("creditcard")
        }
    }

    var dateMark: some View {
        let shape = RoundedRectangle(cornerRadius: corner.radius(Radius.s))

        return VStack(spacing: 0) {
            Self.gold
                .frame(height: 5)

            Text("\(model.state.payment.date.day)")
                .displayFont(.caption2, weight: .bold)
                .monospacedDigit()
                .foregroundStyle(Palette.accentStrong)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .frame(width: Self.markSize, height: Self.markSize)
        .background(Palette.backgroundBottom)
        .clipShape(shape)
        .overlay {
            shape
                .strokeBorder(Palette.accent.opacity(.medium), lineWidth: 1)
        }
    }

    func iconMark(_ icon: Icon?) -> some View {
        let color = icon.flatMap { Color(hex: $0.color) } ?? Palette.accent

        return IconImage(icon, size: 12)
            .foregroundStyle(Palette.accent)
            .frame(width: Self.markSize, height: Self.markSize)
            .overlay {
                RoundedRectangle(cornerRadius: corner.radius(Radius.s))
                    .strokeBorder(color, lineWidth: 1.5)
            }
    }

    func symbolMark(_ systemImage: String) -> some View {
        Image(systemName: systemImage)
            .sansFont(.caption2, weight: .bold)
            .foregroundStyle(Palette.accent)
            .frame(width: Self.markSize, height: Self.markSize)
            .overlay {
                RoundedRectangle(cornerRadius: corner.radius(Radius.s))
                    .strokeBorder(Palette.accent.opacity(.strong), lineWidth: 1.5)
            }
    }
}
