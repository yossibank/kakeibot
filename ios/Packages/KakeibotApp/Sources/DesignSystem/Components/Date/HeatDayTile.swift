import Core
import SwiftUI

public struct HeatDayTile: View {
    @Environment(\.themeStyle.corner) private var corner

    let date: LocalDate
    let today: LocalDate
    let expense: Int
    let peak: Int
    let showsAmount: Bool

    public init(
        _ date: LocalDate,
        today: LocalDate,
        expense: Int,
        peak: Int,
        showsAmount: Bool
    ) {
        self.date = date
        self.today = today
        self.expense = expense
        self.peak = peak
        self.showsAmount = showsAmount
    }

    public var body: some View {
        let heat = DayHeat.ratio(of: expense, peak: peak)
        let shape = RoundedRectangle(cornerRadius: corner
            .radius(showsAmount ? Radius.s : Radius.xs))

        VStack(spacing: 0) {
            Text(String(date.day))
                .displayFont(showsAmount ? .footnote : .caption2)
                .foregroundStyle(date.tint ?? Palette.text)

            if showsAmount {
                Text(Yen.shortText(expense, fraction: expense < Self.wholeFloor ? 1 : 0))
                    .displayFont(.caption2)
                    .monospacedDigit()
                    .foregroundStyle(Palette.accentStrong)
                    .opacity(expense > 0 ? 1 : 0)
                    .privacySensitive()
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        .opacity(date > today ? 0.45 : 1)
        .padding(.horizontal, 1)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DayHeat.color(heat), in: shape)
        .overlay {
            if date == today {
                shape.strokeBorder(Palette.accent, lineWidth: 1)
            }
        }
    }
}

private extension HeatDayTile {
    static let wholeFloor = 1_000_000
}

#Preview {
    if let date = LocalDate("2026-12-12") {
        HStack(spacing: Spacing.xxs) {
            HeatDayTile(date, today: date, expense: 3200, peak: 15180, showsAmount: true)
            HeatDayTile(date, today: date, expense: 15180, peak: 15180, showsAmount: true)
            HeatDayTile(date, today: date, expense: 0, peak: 15180, showsAmount: true)
        }
        .frame(height: 48)
        .padding()
        .background(Palette.background)
    }
}
