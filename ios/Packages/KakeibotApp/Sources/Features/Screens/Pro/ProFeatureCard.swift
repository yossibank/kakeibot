import DesignSystem
import SwiftUI

struct ProFeatureCard: View {
    let feature: ProFeature

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            HStack(spacing: Spacing.m) {
                Image(systemName: feature.systemImage)
                    .sansFont(.footnote, weight: .medium)
                    .foregroundStyle(Palette.accent)
                    .frame(width: 38, height: 38)
                    .background(Palette.lit.opacity(.subtle), in: Circle())

                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text(feature.name)
                        .textFont(.caption2, weight: .semibold)
                        .tracking(1)
                        .foregroundStyle(Palette.accent)

                    Text(feature.headline)
                        .displayFont(.callout, weight: .semibold)
                        .foregroundStyle(Palette.text)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            FeatureArt(kind: feature.art)

            VStack(alignment: .leading, spacing: Spacing.s) {
                ForEach(feature.points, id: \.self) { point in
                    HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundStyle(Palette.accent)

                        Text(point)
                            .foregroundStyle(Palette.text)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .textFont(.footnote)
                }
            }
        }
        .padding(Spacing.l)
        .card()
    }
}
