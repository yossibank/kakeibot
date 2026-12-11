import DesignSystem
import SwiftUI

struct WhatsNewVoiceScene: View {
    let step: Step

    var body: some View {
        switch step {
        case .listen:
            listen

        case .filled:
            filled

        case .button:
            amountRow
                .whatsNewTapped()
        }
    }
}

extension WhatsNewVoiceScene {
    enum Step: Hashable, Sendable {
        case button
        case listen
        case filled
    }
}

private extension WhatsNewVoiceScene {
    var amountRow: some View {
        HStack(spacing: Spacing.xs) {
            Text("金額")
                .textFont(size: .micro, weight: .semibold)
                .foregroundStyle(Palette.subtext)

            Spacer(minLength: 2)

            circle("doc.text.viewfinder")

            circle("mic")
        }
        .padding(.horizontal, Spacing.s)
        .frame(height: 40)
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
    }

    var listen: some View {
        VStack(spacing: Spacing.s) {
            HStack(spacing: Spacing.xxs) {
                ForEach(Self.bars.indices, id: \.self) { index in
                    Capsule()
                        .fill(Palette.accent)
                        .frame(width: 3, height: Self.bars[index])
                }
            }
            .frame(height: 32)

            Text("ランチ 980円\nカードで")
                .textFont(size: .caption, weight: .semibold)
                .foregroundStyle(Palette.accentStrong)
                .multilineTextAlignment(.center)
        }
        .padding(Spacing.s)
        .frame(maxWidth: .infinity)
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
    }

    var filled: some View {
        VStack(spacing: 0) {
            row("カテゴリ", value: "食費", isMarked: false)

            Hairline()

            row("支払い元", value: "カード", isMarked: true)

            Hairline()

            HStack(spacing: Spacing.xs) {
                Text("金額")
                    .textFont(size: .micro, weight: .semibold)
                    .foregroundStyle(Palette.subtext)

                Spacer(minLength: 2)

                AmountText(980, font: .size(.headline, weight: .bold), color: Palette.accentStrong)
            }
            .frame(height: 32)
        }
        .padding(.horizontal, Spacing.s)
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
    }

    func circle(_ systemImage: String) -> some View {
        Image(systemName: systemImage)
            .textFont(size: .caption, weight: .semibold)
            .foregroundStyle(Palette.accent)
            .frame(width: 26, height: 26)
            .overlay {
                Circle()
                    .stroke(Palette.accent.opacity(.medium), lineWidth: 1)
            }
    }

    func row(
        _ label: String,
        value: String,
        isMarked: Bool
    ) -> some View {
        HStack(spacing: Spacing.xs) {
            Text(label)
                .foregroundStyle(Palette.subtext)

            Spacer(minLength: 2)

            Text(value)
                .foregroundStyle(Palette.text)
                .underline(isMarked, color: Palette.accent.opacity(.medium))
        }
        .textFont(size: .micro, weight: .semibold)
        .frame(height: 28)
    }
}

private extension WhatsNewVoiceScene {
    static let bars: [CGFloat] = [4, 8, 14, 22, 30, 22, 26, 16, 10, 6, 4]
}
