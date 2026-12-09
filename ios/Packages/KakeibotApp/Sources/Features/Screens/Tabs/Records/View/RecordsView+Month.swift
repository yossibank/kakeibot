import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension RecordsView {
    var monthTextTransition: ContentTransition {
        .numericText(countsDown: !model.state.cursor.isMovingForward)
    }

    var canSwipeMonth: Bool {
        !model.state.fields.isSearching && selection == nil
    }

    @ViewBuilder
    var monthContent: some View {
        summary

        switch model.input.layout {
        case .list:
            if model.output.isMonthHiddenByFilter {
                filteredEmpty
            } else if model.output.showsNoRecords {
                EmptyPlaceholder(
                    systemImage: "calendar",
                    text: "この月の記録はありません",
                    onRecord: recordAction
                )
            }

            let days = model.output.listDays
            let captions = model.output.listCaptions(in: days)
            let plan = model.output.upcomingPlan

            ForEach(days) { item in
                if selection == nil,
                   let caption = captions[item.date] {
                    listCaption(caption)
                }

                if let day = item.day {
                    dayCard(day)
                        .id(DayCardID(date: item.date, isSelecting: selection != nil))
                } else if let plan = upcomingPlan(startingOn: item.date, in: plan) {
                    upcomingPlanCard(plan)
                }
            }

        case .calendar:
            TwoColumnStack(spacing: Spacing.m, minWidth: Self.wideCalendarWidth) {
                calendar

                shownDayCard
                    .layoutColumn(.trailing)
            }
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.width
            } action: { width in
                layout.calendarWidth = width
            }
        }
    }

    func scrollContent(_ slide: PageSlideProxy) -> some View {
        ScrollView {
            LazyVStack(spacing: Spacing.m) {
                if model.state.fields.isSearching {
                    searchBar

                    filterLine

                    searchContent
                } else {
                    monthPage(slide)
                }
            }
            .padding(.horizontal, Spacing.l)
            .padding(.top, Spacing.s)
            .padding(.bottom, Spacing.xxl)
        }
    }

    @ViewBuilder
    func monthPage(_ slide: PageSlideProxy) -> some View {
        header

        monthStepper(slide)

        toolRow(slide)

        filterLine

        Group {
            monthContent
        }
        .transaction(value: selection != nil) { transaction in
            transaction.animation = nil
        }
        .frame(maxWidth: model.input.layout == .list ? Self.listWidth : nil)
        .pageSlide(slide, page: model.state.cursor.month)
    }

    func monthStepper(_ slide: PageSlideProxy) -> some View {
        PeriodStepper(
            title: model.state.cursor.month.title,
            subtitle: model.output.periodText,
            currentTitle: model.output.isCurrentMonth ? nil : "今月",
            transition: monthTextTransition,
            canMoveForward: true,
            onMove: { months in
                move(months: months, with: slide)
            },
            onCurrent: {
                moveToCurrentMonth(with: slide)
            }
        )
    }

    func upcomingPlan(
        startingOn date: LocalDate,
        in plan: RecordsModel.UpcomingPlan?
    ) -> RecordsModel.UpcomingPlan? {
        guard selection == nil, plan?.days.first?.date == date else {
            return nil
        }

        return plan
    }

    func moveMonth(
        _ direction: PageSwipeDirection,
        with slide: PageSlideProxy
    ) {
        guard canSwipeMonth else {
            return
        }

        switch direction {
        case .forward: move(months: 1, with: slide)
        case .backward: move(months: -1, with: slide)
        }
    }

    func move(
        months: Int,
        with slide: PageSlideProxy
    ) {
        model.head(forward: months > 0)

        slide.run(forward: months > 0) {
            model.move(months: months)
        }
    }

    func moveToCurrentMonth(with slide: PageSlideProxy) {
        let isForward = model.state.cursor.month < model.output.currentMonth

        model.head(forward: isForward)

        slide.run(forward: isForward) {
            model.openCurrentMonth()
        }
    }
}
