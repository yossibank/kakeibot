import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct WhatsNewMonthStartScene: View {
    let step: Step

    var body: some View {
        switch step {
        case .day:
            day

        case .shift:
            shift
                .whatsNewTapped()

        case .period:
            period
        }
    }
}

extension WhatsNewMonthStartScene {
    enum Step: Hashable, Sendable {
        case day
        case shift
        case period
    }
}

private extension WhatsNewMonthStartScene {
    var day: some View {
        VStack(spacing: Spacing.s) {
            Text("月の始まり")
                .textFont(size: .micro, weight: .semibold)
                .tracking(1)
                .foregroundStyle(Palette.accent)

            HStack(spacing: Spacing.xs) {
                ForEach(23...27, id: \.self) { day in
                    let isSelected = day == 25

                    Text("\(day)")
                        .textFont(size: .caption, weight: isSelected ? .bold : .regular)
                        .monospacedDigit()
                        .foregroundStyle(isSelected ? Palette.backgroundTop : Palette.text)
                        .frame(width: 22, height: 22)
                        .background(isSelected ? Palette.accent : .clear, in: Circle())
                }
            }

            Text("毎月 25 日")
                .textFont(size: .caption)
                .foregroundStyle(Palette.subtext)
        }
        .padding(.vertical, Spacing.m)
        .frame(maxWidth: .infinity)
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
    }

    var shift: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            Text("土日・祝日のとき")
                .textFont(size: .micro, weight: .semibold)
                .foregroundStyle(Palette.accent)

            ForEach(HolidayShift.allCases, id: \.self) { shift in
                let isSelected = shift == .previous

                Text(shift.title)
                    .textFont(size: .caption, weight: isSelected ? .semibold : .regular)
                    .foregroundStyle(isSelected ? Palette.accentStrong : Palette.subtext)
                    .frame(maxWidth: .infinity)
                    .frame(height: 24)
                    .background(SettingsTileStyle.fill(isSelected: isSelected), in: .capsule)
                    .overlay {
                        Capsule()
                            .stroke(SettingsTileStyle.stroke(isSelected: isSelected), lineWidth: 1)
                    }
            }
        }
        .padding(.horizontal, Spacing.m)
    }

    var period: some View {
        VStack(spacing: Spacing.xs) {
            Text("11月の始まり")
                .textFont(size: .caption)
                .foregroundStyle(Palette.subtext)

            HStack(spacing: Spacing.xs) {
                Text("25日(日)")
                    .strikethrough()
                    .foregroundStyle(Palette.hint)

                Image(systemName: "arrow.right")
                    .foregroundStyle(Palette.hint)

                Text("23日(金)")
                    .bold()
                    .foregroundStyle(Palette.accentStrong)
            }
            .textFont(size: .caption)

            Text("10/23〜11/24")
                .displayFont(.body, weight: .bold)
                .foregroundStyle(Palette.accentStrong)
                .padding(.horizontal, Spacing.s)
                .padding(.vertical, Spacing.xxs)
                .background(Palette.lit.opacity(.subtle), in: .capsule)
        }
        .monospacedDigit()
    }
}
