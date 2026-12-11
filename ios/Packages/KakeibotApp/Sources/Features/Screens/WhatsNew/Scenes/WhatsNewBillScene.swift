import Core
import DesignSystem
import SwiftUI

struct WhatsNewBillScene: View {
    let step: Step

    var body: some View {
        switch step {
        case .unpaidButton:
            unpaidButton
                .whatsNewTapped()

        case .unpaidList:
            unpaidList

        case .shiftWallet:
            shiftWallet

        case .shiftChoice:
            shiftChoice
                .whatsNewTapped()

        case .shiftBill:
            shiftBill

        case .unpaidRow:
            unpaidRow
        }
    }
}

extension WhatsNewBillScene {
    enum Step: Hashable, Sendable {
        case unpaidRow
        case unpaidButton
        case unpaidList
        case shiftWallet
        case shiftChoice
        case shiftBill
    }
}

private extension WhatsNewBillScene {
    struct UnpaidEntry {
        let name: String
        let amount: Int
    }
}

private extension WhatsNewBillScene {
    var unpaidRow: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            HStack(spacing: Spacing.xs) {
                Image(systemName: "creditcard")
                    .foregroundStyle(Palette.accent)

                Text("カード")
                    .foregroundStyle(Palette.text)

                Spacer(minLength: 4)

                AmountText(
                    Self.unpaidTotal,
                    font: .size(.caption, weight: .semibold),
                    color: Palette.text
                )
            }
            .textFont(size: .caption, weight: .semibold)

            Text("11/27 引き落とし")
                .textFont(size: .micro)
                .monospacedDigit()
                .foregroundStyle(Palette.subtext)
                .padding(.horizontal, Spacing.s)
                .frame(height: 20)
                .background(Palette.faint, in: .capsule)
        }
        .padding(Spacing.m)
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
    }

    var unpaidButton: some View {
        Label("未払いの記録を見る", systemImage: "list.bullet")
            .textFont(size: .caption, weight: .semibold)
            .foregroundStyle(Palette.accent)
            .padding(.horizontal, Spacing.m)
            .frame(height: 30)
            .overlay {
                Capsule()
                    .stroke(Palette.accent.opacity(.muted), lineWidth: 1)
            }
    }

    var unpaidList: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("11/27 に引き落とし")
                .textFont(size: .micro)
                .foregroundStyle(Palette.subtext)

            AmountText(
                Self.unpaidTotal,
                font: .size(.headline, weight: .bold),
                color: Palette.accentStrong
            )

            ForEach(Self.unpaidEntries, id: \.name) { entry in
                HStack {
                    Text(entry.name)
                        .foregroundStyle(Palette.text)

                    Spacer(minLength: 4)

                    AmountText(entry.amount, font: .size(.caption), color: Palette.subtext)
                }
                .textFont(size: .caption)
            }
        }
        .monospacedDigit()
        .padding(.horizontal, Spacing.m)
    }

    var shiftWallet: some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            Text("支払い元")
                .textFont(size: .micro, weight: .semibold)
                .tracking(1)
                .foregroundStyle(Palette.accent)

            HStack(spacing: Spacing.xs) {
                ForEach(["財布", "カード"], id: \.self) { name in
                    choice(name, isSelected: name == "カード", height: 28)
                }
            }
        }
        .padding(Spacing.m)
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
    }

    var shiftChoice: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("請求")
                .textFont(size: .micro, weight: .semibold)
                .foregroundStyle(Palette.accent)

            ForEach(Array(Recurring.billShiftTitles.enumerated()), id: \.offset) { index, title in
                choice(title, isSelected: index == 1, height: 24)
            }
        }
        .padding(.horizontal, Spacing.m)
    }

    var shiftBill: some View {
        VStack(spacing: Spacing.xs) {
            Text("引き落とし")
                .textFont(size: .caption)
                .foregroundStyle(Palette.subtext)

            HStack(spacing: Spacing.xs) {
                Text("11/27")
                    .strikethrough()
                    .foregroundStyle(Palette.hint)

                Image(systemName: "arrow.right")
                    .foregroundStyle(Palette.hint)

                Text("12/27")
                    .bold()
                    .foregroundStyle(Palette.accentStrong)
            }
            .textFont(size: .caption)

            Text("12月の請求に入る")
                .textFont(size: .caption, weight: .semibold)
                .foregroundStyle(Palette.accentStrong)
                .padding(.horizontal, Spacing.s)
                .padding(.vertical, Spacing.xxs)
                .background(Palette.lit.opacity(.subtle), in: .capsule)
        }
        .monospacedDigit()
    }

    func choice(
        _ title: String,
        isSelected: Bool,
        height: CGFloat
    ) -> some View {
        Text(title)
            .textFont(size: .caption, weight: isSelected ? .semibold : .regular)
            .foregroundStyle(isSelected ? Palette.accentStrong : Palette.subtext)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(SettingsTileStyle.fill(isSelected: isSelected), in: .capsule)
            .overlay {
                Capsule()
                    .stroke(SettingsTileStyle.stroke(isSelected: isSelected), lineWidth: 1)
            }
    }
}

private extension WhatsNewBillScene {
    static let unpaidEntries = [
        UnpaidEntry(name: "スーパー", amount: 3280),
        UnpaidEntry(name: "ドラッグストア", amount: 1460),
        UnpaidEntry(name: "本屋", amount: 1760)
    ]

    static var unpaidTotal: Int {
        unpaidEntries.map(\.amount).reduce(0, +)
    }
}
