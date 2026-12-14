import DesignSystem
import SwiftUI

struct WhatsNewCalendarScene: View {
    let step: Step

    var body: some View {
        switch step {
        case .home:
            home
                .whatsNewTapped()

        case .sizes:
            sizes

        case .heat:
            heat
        }
    }
}

extension WhatsNewCalendarScene {
    enum Step: Hashable, Sendable {
        case home
        case sizes
        case heat
    }
}

private extension WhatsNewCalendarScene {
    var home: some View {
        Grid(horizontalSpacing: Spacing.m, verticalSpacing: Spacing.m) {
            GridRow {
                app
                app
                app
            }

            GridRow {
                app
                app
                app
            }
        }
    }

    var app: some View {
        RoundedRectangle(cornerRadius: Radius.s)
            .fill(Palette.lit.opacity(.soft))
            .frame(width: 28, height: 28)
    }

    var sizes: some View {
        HStack(alignment: .top, spacing: Spacing.s) {
            size("小", width: Self.unit, height: Self.unit)

            VStack(spacing: Spacing.s) {
                size("中", width: Self.wide, height: Self.unit, isPro: true)
                size("大", width: Self.wide, height: Self.wide, isPro: true)
            }
        }
    }

    var heat: some View {
        VStack(spacing: Spacing.xs) {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
                Text("11月")
                    .displayFont(.footnote, weight: .semibold)
                    .foregroundStyle(Palette.text)

                Spacer(minLength: 0)

                AmountText(
                    FeatureArtSample.monthExpense,
                    font: .size(.caption, weight: .semibold),
                    color: Palette.accentStrong
                )
            }
            .fixedSize(horizontal: false, vertical: true)

            FeatureArtCalendar(showsAmount: false)
        }
        .padding(Spacing.s)
        .frame(width: Self.widget, height: Self.widget)
        .card(cornerRadius: Radius.l)
    }

    func size(
        _ title: String,
        width: CGFloat,
        height: CGFloat,
        isPro: Bool = false
    ) -> some View {
        HStack(spacing: Spacing.xs) {
            Text(title)
                .textFont(.footnote, weight: .bold)
                .foregroundStyle(Palette.text)

            if isPro {
                Text("Pro")
                    .textFont(.caption2, weight: .bold)
                    .foregroundStyle(Palette.accent)
            }
        }
        .frame(width: width, height: height)
        .card(cornerRadius: Radius.s)
    }
}

private extension WhatsNewCalendarScene {
    static let unit: CGFloat = 36
    static let wide: CGFloat = 80
    static let widget: CGFloat = 132
}
