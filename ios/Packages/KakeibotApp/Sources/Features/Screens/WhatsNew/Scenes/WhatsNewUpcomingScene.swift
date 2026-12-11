import Core
import DesignSystem
import SwiftUI

struct WhatsNewUpcomingScene: View {
    let step: Step

    var body: some View {
        switch step {
        case .day:
            day

        case .open:
            row(Self.recurrings[0])
                .padding(.horizontal, Spacing.s)
                .card(cornerRadius: Radius.m)
                .padding(.horizontal, Spacing.xs)
                .whatsNewTapped()

        case .captions:
            captions

        case .card:
            planCard(isOpen: false)
                .whatsNewTapped()

        case .opened:
            planCard(isOpen: true)

        case .today:
            VStack(spacing: Spacing.s) {
                planCard(isOpen: false)

                today
            }
        }
    }
}

extension WhatsNewUpcomingScene {
    enum Step: Hashable, Sendable {
        case captions
        case day
        case open
        case card
        case opened
        case today
    }
}

private extension WhatsNewUpcomingScene {
    struct Recurring {
        let name: String
        let amount: Int
    }
}

private extension WhatsNewUpcomingScene {
    var captions: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            caption("これから")

            dayCard(title: "25日", weekday: "（水）", isToday: false)

            caption("これまで")

            dayCard(title: "17日", weekday: "（火）", isToday: true)
        }
        .padding(.horizontal, Spacing.s)
    }

    var day: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            dayTitle("25日", weekday: "（水）", isToday: false)

            Hairline(thickness: 1)

            Text("予定の固定費")
                .textFont(size: .micro)
                .tracking(1)
                .foregroundStyle(Palette.hint)

            ForEach(Self.recurrings, id: \.name) { recurring in
                row(recurring)
            }
        }
        .padding(Spacing.s)
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
    }

    var today: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            dayTitle("17日", weekday: "（火）", isToday: true)

            HStack(spacing: Spacing.xs) {
                Text("ランチ")
                    .foregroundStyle(Palette.text)

                Spacer(minLength: 4)

                AmountText(850, type: .expense, font: .size(.caption, weight: .medium))
            }
            .textFont(size: .caption)
            .frame(height: 24)
        }
        .padding(Spacing.s)
        .card(cornerRadius: Radius.m)
        .padding(.horizontal, Spacing.xs)
    }

    func planCard(isOpen: Bool) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack(spacing: Spacing.xs) {
                Image(systemName: "repeat")
                    .foregroundStyle(Palette.accent)

                Text("予定の固定費")
                    .textFont(size: .caption, weight: .semibold)
                    .foregroundStyle(Palette.text)
                    .fixedSize()

                Spacer(minLength: 0)

                Image(systemName: isOpen ? "chevron.up" : "chevron.down")
                    .foregroundStyle(Palette.accent)
            }
            .textFont(size: .micro, weight: .semibold)

            if isOpen {
                ForEach(Self.recurrings, id: \.name) { recurring in
                    Hairline(thickness: 1)

                    row(recurring)
                }
            } else {
                HStack(spacing: Spacing.xs) {
                    Text("\(Self.recurrings.count) 件")
                        .textFont(size: .micro, weight: .semibold)
                        .foregroundStyle(Palette.accentStrong)

                    Spacer(minLength: 4)

                    AmountText(Self.total, type: .expense, font: .size(.caption, weight: .bold))
                }
            }
        }
        .padding(Spacing.s)
        .card(cornerRadius: Radius.m, isDashed: true)
        .padding(.horizontal, Spacing.xs)
    }

    func caption(_ title: String) -> some View {
        Text(title)
            .textFont(size: .micro, weight: .semibold)
            .tracking(2)
            .foregroundStyle(Palette.accent)
    }

    func dayCard(
        title: String,
        weekday: String,
        isToday: Bool
    ) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            dayTitle(title, weekday: weekday, isToday: isToday)

            Capsule()
                .fill(Palette.hairline)
                .frame(width: 64, height: 3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(Spacing.s)
        .card(cornerRadius: Radius.s)
    }

    func dayTitle(
        _ title: String,
        weekday: String,
        isToday: Bool
    ) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.xxs) {
            Text(title)
                .textFont(size: .small, weight: .semibold)
                .foregroundStyle(Palette.accentStrong)

            Text(weekday)
                .textFont(size: .micro)
                .foregroundStyle(Palette.subtext)

            if isToday {
                Text("今日")
                    .textFont(size: .micro, weight: .semibold)
                    .foregroundStyle(Palette.accent)
            }
        }
    }

    func row(_ recurring: Recurring) -> some View {
        HStack(spacing: Spacing.xs) {
            Image(systemName: "repeat")
                .foregroundStyle(Palette.hint)

            Text(recurring.name)
                .foregroundStyle(Palette.subtext)

            Spacer(minLength: 4)

            AmountText(recurring.amount, type: .expense, font: .size(.caption, weight: .medium))
                .opacity(0.6)

            Image(systemName: "chevron.right")
                .foregroundStyle(Palette.hint)
        }
        .textFont(size: .caption)
        .frame(height: 28)
    }
}

private extension WhatsNewUpcomingScene {
    static let recurrings = [
        Recurring(name: "家賃", amount: 85000),
        Recurring(name: "スマホ", amount: 3000)
    ]

    static var total: Int {
        recurrings.reduce(0) {
            $0 + $1.amount
        }
    }
}
