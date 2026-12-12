import Core
import DesignSystem
import SwiftUI

struct FeatureArt: View {
    @Environment(\.themeStyle.corner) private var corner
    @Environment(\.themeStyle) private var themeStyle

    let kind: Kind

    var body: some View {
        FeatureArtCanvas(width: Self.width, height: Self.height) {
            content
        }
        .padding(.vertical, Spacing.m)
        .padding(.horizontal, Spacing.s)
        .background(Palette.faint, in: .rect(cornerRadius: corner.radius(Radius.l)))
        .overlay {
            RoundedRectangle(cornerRadius: corner.radius(Radius.l))
                .stroke(Palette.hairline, lineWidth: 1)
        }
    }
}

extension FeatureArt {
    enum Kind: Hashable, Sendable {
        case receipt
        case lastYear
        case sync
        case share
        case theme
        case fonts
    }
}

private extension FeatureArt {
    struct FontSample: Hashable {
        let font: ThemeFont
        let title: String
    }
}

private extension FeatureArt {
    @ViewBuilder
    var content: some View {
        switch kind {
        case .receipt: receipt
        case .lastYear: FeatureArtLastYear()
        case .sync: sync
        case .share: share
        case .theme: theme
        case .fonts: fonts
        }
    }

    var receipt: some View {
        HStack(spacing: Spacing.m) {
            FeatureArtReceipt(showsViewfinder: true)
                .rotationEffect(.degrees(-4))
                .padding(Spacing.m)

            arrow

            VStack(spacing: Spacing.s) {
                FeatureArtSlip()

                EntryItemButton(
                    count: FeatureArtSample.items.count,
                    total: FeatureArtSample.total,
                    adjustment: 0
                ) {}
                    .allowsHitTesting(false)
            }
            .frame(width: 156)
        }
    }

    var sync: some View {
        HStack(spacing: Spacing.l) {
            phone("いまの iPhone")

            VStack(spacing: Spacing.xs) {
                Image(systemName: "checkmark.icloud")
                    .font(.system(size: 26, weight: .light))
                    .foregroundStyle(Palette.accent)

                Image(systemName: "arrow.left.arrow.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Palette.hint)

                Text("自動でそろう")
                    .font(.display(size: 9, weight: .semibold, in: themeStyle.textFont))
                    .foregroundStyle(Palette.accentStrong)
            }

            phone("新しい iPhone")
        }
    }

    var share: some View {
        HStack(spacing: Spacing.m) {
            member("自分", systemImage: "person.fill")

            VStack(alignment: .leading, spacing: Spacing.s) {
                HStack {
                    Text("家族の財布")
                        .textFont(.caption2, weight: .semibold)
                        .foregroundStyle(Palette.accentStrong)

                    Spacer(minLength: 4)

                    Image(systemName: "person.2.fill")
                        .font(.system(size: 10))
                        .foregroundStyle(Palette.accent)
                }

                AmountText(32400, font: .size(.title3, weight: .bold), color: Palette.text)

                VStack(spacing: Spacing.xs) {
                    sharedRow("自", title: "スーパー", amount: 2180)
                    sharedRow("家", title: "ドラッグストア", amount: 1340)
                    sharedRow("自", title: "電気代", amount: 6820)
                }
            }
            .padding(Spacing.m)
            .frame(width: 168)
            .card(cornerRadius: Radius.m)

            member("家族", systemImage: "person.fill")
        }
    }

    var theme: some View {
        HStack(alignment: .top, spacing: Spacing.m) {
            ForEach(Self.themeSamples, id: \.self) { preset in
                VStack(spacing: Spacing.xs) {
                    ThemePreview(palette: preset.palette)
                        .frame(width: Self.themeWidth)

                    Text(preset.title)
                        .font(.display(size: 9, in: themeStyle.textFont))
                        .foregroundStyle(Palette.subtext)
                }
            }

            VStack(spacing: Spacing.xs) {
                VStack(spacing: Spacing.xs) {
                    Image(systemName: "paintpalette")
                        .font(.system(size: 20, weight: .light))

                    Text("自分で\n作る")
                        .font(.display(size: 10, weight: .semibold, in: themeStyle.textFont))
                        .multilineTextAlignment(.center)
                }
                .foregroundStyle(Palette.accent)
                .frame(width: Self.themeWidth, height: 132)
                .overlay {
                    RoundedRectangle(cornerRadius: Radius.m)
                        .stroke(Palette.accent, style: StrokeStyle(lineWidth: 1.2, dash: [4, 3]))
                }

                Text("Pro")
                    .font(.display(size: 9, weight: .bold, in: themeStyle.textFont))
                    .foregroundStyle(Palette.accentStrong)
            }
        }
    }

    var fonts: some View {
        VStack(spacing: Spacing.xs) {
            ForEach(Self.fontSamples, id: \.self) { sample in
                HStack(alignment: .firstTextBaseline) {
                    Text(sample.title)
                        .font(.display(size: 10, in: themeStyle.textFont))
                        .foregroundStyle(Palette.subtext)
                        .frame(width: 64, alignment: .leading)

                    Text("今月あと \(Yen.text(FeatureArtSample.remaining))")
                        .font(.display(size: 21, weight: .bold, in: sample.font))
                        .monospacedDigit()
                        .foregroundStyle(Palette.accentStrong)
                        .lineLimit(1)

                    Spacer(minLength: 0)
                }
                .padding(.horizontal, Spacing.m)
                .padding(.vertical, Spacing.xs)
                .background(Palette.card, in: .rect(cornerRadius: Radius.s))
            }
        }
    }

    var arrow: some View {
        Image(systemName: "arrow.right")
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(Palette.hint)
    }

    func phone(_ title: String) -> some View {
        VStack(spacing: Spacing.xs) {
            FeatureArtPhone {
                FeatureArtMiniHome()
            }

            Text(title)
                .font(.display(size: 9, in: themeStyle.textFont))
                .foregroundStyle(Palette.subtext)
        }
    }

    func member(
        _ title: String,
        systemImage: String
    ) -> some View {
        VStack(spacing: Spacing.xs) {
            Image(systemName: systemImage)
                .font(.system(size: 18))
                .foregroundStyle(Palette.accent)
                .frame(width: 44, height: 44)
                .background(Palette.lit.opacity(.subtle), in: Circle())
                .overlay {
                    Circle()
                        .stroke(Palette.outline, lineWidth: 1)
                }

            Text(title)
                .font(.display(size: 9, in: themeStyle.textFont))
                .foregroundStyle(Palette.subtext)
        }
    }

    func sharedRow(
        _ initial: String,
        title: String,
        amount: Int
    ) -> some View {
        HStack(spacing: Spacing.xs) {
            Text(initial)
                .font(.display(size: 7, weight: .bold, in: themeStyle.textFont))
                .foregroundStyle(Palette.backgroundTop)
                .frame(width: 14, height: 14)
                .background(Palette.accent, in: Circle())

            Text(title)
                .font(.display(size: 9, in: themeStyle.textFont))
                .foregroundStyle(Palette.text)

            Spacer(minLength: 4)

            AmountText(
                amount,
                font: .fixed(.display(size: 9, in: themeStyle.displayFont)),
                color: Palette.text
            )
        }
    }
}

private extension FeatureArt {
    static let width: CGFloat = 330
    static let height: CGFloat = 170
    static let themeSamples: [ThemePreset] = [.sage, .navy]
    static let themeWidth: CGFloat = 92

    static let fontSamples = [
        FontSample(font: .rounded, title: "丸ゴシック"),
        FontSample(font: .handwriting, title: "手書き"),
        FontSample(font: .dot, title: "ドット"),
        FontSample(font: .pop, title: "ポップ")
    ]
}
