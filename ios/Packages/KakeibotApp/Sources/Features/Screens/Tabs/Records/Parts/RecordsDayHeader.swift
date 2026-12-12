import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct RecordsDayHeader: View {
    let model: RecordsModel
    let date: LocalDate
    let day: EntryDay?
    let onOpenMarkMenu: (CGRect) -> Void

    var body: some View {
        Group {
            if let selection = model.state.fields.selection,
               let day {
                HStack(alignment: .firstTextBaseline, spacing: Spacing.m) {
                    selectButton(day, in: selection)

                    ViewThatFits(in: .horizontal) {
                        row(isCompact: false, hasButtons: false)

                        stack(hasButtons: false)
                    }
                }
            } else {
                ViewThatFits(in: .horizontal) {
                    row(isCompact: false, hasButtons: true)

                    row(isCompact: true, hasButtons: true)

                    stack(hasButtons: true)
                }
            }
        }
        .padding(.top, Spacing.m)
        .padding(.bottom, Spacing.s)
    }
}

private extension RecordsDayHeader {
    enum TotalsAlignment: AlignmentID {
        static func defaultValue(in context: ViewDimensions) -> CGFloat {
            context[VerticalAlignment.center]
        }
    }
}

private extension RecordsDayHeader {
    var detailRow: some View {
        HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
            if let holiday {
                holidayText(holiday)
                    .fixedSize()
            }

            Spacer(minLength: 8)

            if let shownTotals {
                RecordsDayTotals(day: shownTotals, isCompact: false)
                    .fixedSize()
            }
        }
    }

    var detailStack: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            if let holiday {
                holidayText(holiday)
                    .fixedSize()
            }

            if let shownTotals {
                RecordsDayTotals(day: shownTotals, isCompact: false)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .frame(maxWidth: .infinity, alignment: .trailing)
            }
        }
    }

    func row(
        isCompact: Bool,
        hasButtons: Bool
    ) -> some View {
        HStack(alignment: .dayTotals, spacing: Spacing.m) {
            HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
                title

                if let holiday {
                    holidayText(holiday)
                }

                Spacer(minLength: 8)

                if let day {
                    RecordsDayTotals(day: day, isCompact: isCompact)
                        .fixedSize()
                        .alignmentGuide(.dayTotals) { $0[VerticalAlignment.center] }
                }
            }

            if hasButtons {
                buttons
            }
        }
    }

    func stack(hasButtons: Bool) -> some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack(spacing: Spacing.m) {
                title

                Spacer(minLength: 8)

                if hasButtons {
                    buttons
                }
            }

            if holiday != nil || shownTotals != nil {
                ViewThatFits(in: .horizontal) {
                    detailRow

                    detailStack
                }
            }
        }
    }

    func holidayText(_ holiday: String) -> some View {
        Text(holiday)
            .textFont(.caption2)
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .foregroundStyle(Palette.holiday)
    }

    func selectButton(
        _ day: EntryDay,
        in selection: Set<Entry.ID>
    ) -> some View {
        Button {
            model.select(model.output.toggling(day, in: selection))
        } label: {
            SelectionMark(isSelected: model.output.isSelected(day, in: selection))
                .frame(minHeight: 26)
                .tapArea(RecordsDayButtons.tapOutsets)
        }
        .buttonStyle(.plain)
    }
}

private extension RecordsDayHeader {
    var title: RecordsDayTitle {
        RecordsDayTitle(date: date, today: model.input.today)
    }

    var buttons: RecordsDayButtons {
        RecordsDayButtons(
            model: model,
            date: date,
            onOpenMarkMenu: onOpenMarkMenu
        )
    }

    var holiday: String? {
        Holiday.name(of: date)
    }

    var shownTotals: EntryDay? {
        guard let day, day.expenseTotal > 0 || day.incomeTotal > 0 else {
            return nil
        }

        return day
    }
}

private extension VerticalAlignment {
    static let dayTotals = VerticalAlignment(RecordsDayHeader.TotalsAlignment.self)
}
