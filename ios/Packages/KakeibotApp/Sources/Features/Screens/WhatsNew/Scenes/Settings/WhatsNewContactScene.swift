import DesignSystem
import SwiftUI

struct WhatsNewContactScene: View {
    let step: Step

    var body: some View {
        switch step {
        case .settings:
            settingsButton
                .whatsNewTapped()

        case .choose:
            menu

        case .send:
            form
        }
    }
}

extension WhatsNewContactScene {
    enum Step: Hashable, Sendable {
        case settings
        case choose
        case send
    }
}

private extension WhatsNewContactScene {
    struct Item: Hashable {
        let systemImage: String
        let name: String
    }
}

private extension WhatsNewContactScene {
    var settingsButton: some View {
        Image(systemName: "gearshape")
            .font(.system(size: 30))
            .foregroundStyle(Palette.accent)
            .frame(width: 64, height: 64)
            .background(Palette.lit.opacity(.subtle), in: .rect(cornerRadius: Radius.l))
    }

    var menu: some View {
        VStack(spacing: 0) {
            ForEach(Self.items, id: \.self) { item in
                if item != Self.items.first {
                    Hairline()
                }

                HStack(spacing: Spacing.s) {
                    Image(systemName: item.systemImage)
                        .foregroundStyle(Palette.accent)
                        .frame(width: 18)

                    Text(item.name)
                        .foregroundStyle(Palette.text)

                    Spacer(minLength: 2)

                    Image(systemName: "chevron.right")
                        .foregroundStyle(Palette.hint)
                }
                .textFont(.caption2, weight: .semibold)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, Spacing.s)
                .frame(height: 40)
            }
        }
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
        .whatsNewTapped()
    }

    var form: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            Text("ご意見・機能要望")
                .textFont(.caption2, weight: .semibold)
                .foregroundStyle(Palette.accentStrong)

            VStack(alignment: .leading, spacing: Spacing.xs) {
                ForEach(Self.lines, id: \.self) { width in
                    Capsule()
                        .fill(Palette.hint.opacity(.muted))
                        .frame(width: width, height: 4)
                }
            }
            .padding(Spacing.s)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.faint, in: .rect(cornerRadius: Radius.s))

            Text("送信")
                .textFont(.caption2, weight: .bold)
                .foregroundStyle(Palette.background)
                .frame(maxWidth: .infinity)
                .frame(height: 28)
                .background(Palette.accent, in: .capsule)
                .whatsNewTapped()
        }
        .padding(Spacing.s)
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
    }
}

private extension WhatsNewContactScene {
    static let lines: [CGFloat] = [88, 72, 96]

    static let items = [
        Item(systemImage: "lightbulb", name: "ご意見・機能要望"),
        Item(systemImage: "questionmark.bubble", name: "ご質問・不具合")
    ]
}
