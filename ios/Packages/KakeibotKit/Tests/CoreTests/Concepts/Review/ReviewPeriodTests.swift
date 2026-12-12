import Core
import Testing

struct ReviewPeriodTests {
    @Test(arguments: try periodCases)
    func findsPeriodAndPrevious(fixture: PeriodCase) {
        let period = ReviewPeriod(
            scale: fixture.scale,
            containing: fixture.date,
            monthStartDay: fixture.monthStartDay,
            weekStart: fixture.weekStart
        )

        let previous = period.previous

        #expect(period.range == fixture.start...fixture.end)
        #expect(previous.range == fixture.previousStart...fixture.previousEnd)
        #expect(previous.adding(1) == period)
    }

    @Test(arguments: try periodCases)
    func cutsPreviousToSameElapsedDays(fixture: PeriodCase) {
        let period = ReviewPeriod(
            scale: fixture.scale,
            containing: fixture.date,
            monthStartDay: fixture.monthStartDay,
            weekStart: fixture.weekStart
        )

        let today = fixture.today ?? fixture.date
        let range = period.comparisonRange(today: today)
        #expect(range == fixture.comparisonStart...fixture.comparisonEnd)
    }

    @Test(arguments: try periodCases)
    func movesSeveralPeriods(fixture: PeriodCase) {
        let period = ReviewPeriod(
            scale: fixture.scale,
            containing: fixture.date,
            monthStartDay: fixture.monthStartDay,
            weekStart: fixture.weekStart
        )

        let back = period.adding(-3)
        let stepped = period.previous.previous.previous

        #expect(back == stepped)
        #expect(back.adding(3) == period)
    }

    @Test
    func cutsSameMonthOfLastYearToElapsedDays() throws {
        let leapDay = try #require(LocalDate("2028-02-29"))
        let start = try #require(LocalDate("2027-02-01"))
        let end = try #require(LocalDate("2027-02-28"))
        let middle = try #require(LocalDate("2028-02-10"))
        let middleEnd = try #require(LocalDate("2027-02-10"))

        let period = ReviewPeriod(
            scale: .month,
            containing: leapDay,
            monthStartDay: .first,
            weekStart: .sunday
        )

        #expect(period.comparisonRange(today: leapDay, back: 12) == start...end)
        #expect(period.comparisonRange(today: middle, back: 12) == start...middleEnd)
    }
}

extension ReviewPeriodTests {
    struct PeriodCase: Decodable, Sendable {
        let scale: ReviewPeriod.Scale
        let date: LocalDate
        let monthStartDay: MonthStartDay
        let weekStart: Weekday
        let start: LocalDate
        let end: LocalDate
        let previousStart: LocalDate
        let previousEnd: LocalDate
        let today: LocalDate?
        let comparisonStart: LocalDate
        let comparisonEnd: LocalDate
    }
}

private extension ReviewPeriodTests {
    static var periodCases: [PeriodCase] {
        get throws {
            try CoreFixture.cases("review/review-period.json")
        }
    }
}
