import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension RecordsView {
    var plannedRule: some View {
        EntryRuleShape()
            .stroke(Palette.accent.opacity(.medium), style: .dashed)
            .frame(height: 1)
    }

    func dayCard(_ day: EntryDay) -> some View {
        let rows = model.output.rows(for: day)

        return VStack(spacing: 0) {
            dayHeader(day.date, day: day)

            ForEach(rows) { row in
                recordRow(row)

                itemList(row)
            }

            adjustmentList(on: day.date)

            if selection == nil {
                let upcoming = model.output.listRecurrings(on: day.date)

                if !upcoming.isEmpty {
                    upcomingList(upcoming, on: day.date)
                        .padding(.top, Spacing.s)
                        .overlay(alignment: .top) {
                            plannedRule
                        }
                }
            }
        }
        .padding(.horizontal, Spacing.l)
        .padding(.bottom, Spacing.xs)
        .card()
        .sharesTextScale(id: rows)
    }

    func upcomingList(
        _ recurrings: [Recurring],
        on date: LocalDate
    ) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text("予定の固定費")
                .textFont(.caption2)
                .tracking(2)
                .foregroundStyle(Palette.hint)
                .padding(.bottom, Spacing.xs)

            ForEach(recurrings, id: \.id) { recurring in
                Button {
                    onOpenRecurring(recurring.id)
                } label: {
                    upcomingRow(recurring, on: date)
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.bottom, Spacing.s)
    }

    func upcomingRow(
        _ recurring: Recurring,
        on date: LocalDate
    ) -> some View {
        let amount = model.output.amount(of: recurring, on: date)

        return HStack(spacing: Spacing.m) {
            Image(systemName: "repeat")
                .sansFont(.footnote, weight: .light)
                .foregroundStyle(Palette.hint)

            Text(model.output.title(of: recurring))
                .textFont(.subheadline)
                .foregroundStyle(Palette.subtext)
                .lineLimit(2)

            Spacer()

            AmountText(amount, type: recurring.type, font: .size(.subheadline))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .layoutPriority(1)
                .opacity(0.6)

            DisclosureMark()
        }
        .padding(.vertical, Spacing.s)
        .contentShape(.rect)
    }

    func listCaption(_ title: String) -> some View {
        Text(title)
            .textFont(.caption2)
            .tracking(2)
            .foregroundStyle(Palette.accent)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, Spacing.l)
            .padding(.top, Spacing.xs)
    }

    @ViewBuilder
    func recordRow(_ row: EntryRowItem) -> some View {
        let isFresh = model.state.presented.freshIds.contains(row.id)

        if let selection {
            let isSelected = selection.contains(row.id)

            Button {
                toggleSelection(row.id)
            } label: {
                HStack(spacing: Spacing.m) {
                    SelectionMark(isSelected: isSelected)

                    EntryRow(row, isFresh: isFresh)
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .freshGlow(isFresh)
            .topHairline()
        } else {
            Button {
                onOpenEntry(row.id)
            } label: {
                EntryRow(row, isFresh: isFresh)
            }
            .buttonStyle(.plain)
            .freshGlow(isFresh)
            .topHairline()
        }
    }

    @ViewBuilder
    func adjustmentList(on date: LocalDate) -> some View {
        if selection == nil {
            ForEach(model.output.adjustmentRows(on: date)) { row in
                Button {
                    model.present(.adjustment(row))
                } label: {
                    RecordsAdjustmentRow(row: row)
                }
                .buttonStyle(.plain)
                .topHairline()
            }
        }
    }

    func dayHeader(
        _ date: LocalDate,
        day: EntryDay?
    ) -> RecordsDayHeader {
        RecordsDayHeader(
            model: model,
            date: date,
            day: day
        ) { anchor in
            openMarkMenu(on: date, anchor: anchor)
        }
    }

    func openMarkMenu(on date: LocalDate, anchor: CGRect) {
        layout.markAnchor = anchor

        withAnimation(Motion.quick) {
            model.present(.markMenu(date))
        }
    }

    func closeMarkMenu() {
        withAnimation(Motion.quick) {
            model.closeMarkMenu()
        }
    }
}

private extension RecordsView {
    func toggleSelection(_ id: Entry.ID) {
        guard let selection else {
            return
        }

        model.select(model.output.toggling(id, in: selection))
    }
}
