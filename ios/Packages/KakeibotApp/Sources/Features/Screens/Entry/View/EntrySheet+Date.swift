import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntrySheet {
    static let dateSpacing: CGFloat = 8

    static let quickDays = [
        QuickDay(title: "今日", offset: 0),
        QuickDay(title: "昨日", offset: -1),
        QuickDay(title: "おととい", offset: -2)
    ]

    var dateBinding: Binding<LocalDate> {
        Binding(
            get: {
                model.state.payment.date
            },
            set: { date in
                withAnimation(.snappy) {
                    model.setDate(date)
                }
            }
        )
    }

    var dateDeck: some View {
        VStack(spacing: Self.dateSpacing) {
            HStack(spacing: Spacing.s) {
                ForEach(Self.quickDays, id: \.offset) { quickDay in
                    let date = today.adding(days: quickDay.offset)

                    ChipButton(quickDay.title, isSelected: model.state.payment.date == date) {
                        dateBinding.wrappedValue = date
                    }
                }

                Spacer(minLength: 0)
            }

            MonthCalendar(
                selection: dateBinding,
                today: today,
                weekStart: model.input.weekStart,
                isCompact: true
            )
        }
    }
}
