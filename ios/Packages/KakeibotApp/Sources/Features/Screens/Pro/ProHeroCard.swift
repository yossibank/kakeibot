import Core
import DesignSystem
import SwiftUI

struct ProHeroCard: View {
    @Environment(\.themeStyle.corner) var corner

    let price: String?

    var body: some View {
        VStack(spacing: Spacing.m) {
            emblem

            titles

            priceTag

            RowOrColumnLayout(rowSpacing: Spacing.m, columnSpacing: Spacing.s) {
                promises
            }
        }
        .padding(.horizontal, Spacing.xl)
        .padding(.vertical, Spacing.xxl)
        .frame(maxWidth: .infinity)
        .background(Palette.proNight, in: .rect(cornerRadius: radius))
        .overlay {
            RoundedRectangle(cornerRadius: innerRadius)
                .stroke(Palette.proGold, lineWidth: 1.2)
                .padding(Spacing.xs)
                .opacity(0.6)
        }
        .overlay {
            RoundedRectangle(cornerRadius: radius)
                .stroke(Palette.proGold, lineWidth: 1)
        }
        .shadow(color: .black.opacity(.soft), radius: 12, y: 6)
    }
}

private extension ProHeroCard {
    var emblem: some View {
        Image(systemName: "sparkles")
            .font(.system(size: 26, weight: .light))
            .foregroundStyle(Palette.proGold)
            .frame(width: 56, height: 56)
            .overlay {
                Circle()
                    .stroke(Palette.proGold, lineWidth: 1)
            }
    }

    var titles: some View {
        VStack(spacing: Spacing.xs) {
            Text("かけいぼっと Pro")
                .displayFont(.title, weight: .medium)
                .foregroundStyle(Palette.proGold)
                .lineLimit(1)
                .minimumScaleFactor(0.6)

            Text("毎日の家計簿を、もっと手軽に、自分らしく")
                .textFont(.caption)
                .foregroundStyle(.white.opacity(.strong))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    var priceTag: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
            if let price {
                Text(price)
                    .displayFont(.largeTitle, weight: .bold)
                    .monospacedDigit()
                    .foregroundStyle(.white)
            }

            Text("買い切り")
                .textFont(.caption, weight: .semibold)
                .tracking(2)
                .foregroundStyle(Palette.proInk)
                .padding(.horizontal, Spacing.s)
                .padding(.vertical, Spacing.xs)
                .background(Palette.proGold, in: .capsule)
        }
    }

    var promises: some View {
        ForEach(Self.promiseTitles, id: \.self) { title in
            Label(title, systemImage: "checkmark")
                .textFont(.caption2, weight: .semibold)
                .foregroundStyle(.white.opacity(.strong))
                .labelStyle(PromiseLabelStyle())
        }
    }
}

private extension ProHeroCard {
    static let promiseTitles = [
        "ずっと使える",
        "家族も使える",
        "これからの機能も"
    ]

    var radius: CGFloat {
        corner.radius(Radius.xxl)
    }

    var innerRadius: CGFloat {
        max(radius - 4, 0)
    }
}

private struct PromiseLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Spacing.xs) {
            configuration.icon
                .foregroundStyle(Palette.proMark)

            configuration.title
                .lineLimit(1)
                .fixedSize()
        }
    }
}
