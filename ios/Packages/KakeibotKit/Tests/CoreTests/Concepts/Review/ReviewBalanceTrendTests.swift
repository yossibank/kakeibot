import Core
import Foundation
import Testing

struct ReviewBalanceTrendTests {
    @Test
    func listsBalanceOfRecordedPeriodsUpToCurrent() throws {
        let entries = try [
            Self.entry(.income, 200_000, on: "2026-08-25"),
            Self.entry(.expense, 230_000, on: "2026-08-26"),
            Self.entry(.income, 250_000, on: "2026-10-10"),
            Self.entry(.expense, 980, on: "2026-10-12"),
            Self.entry(.transfer, 50000, on: "2026-10-12"),
            Self.entry(.expense, 9999, on: "2026-11-01")
        ]

        let trend = try ReviewBalanceTrend(
            entries: entries,
            period: Self.period(.month, on: "2026-10-12")
        )

        #expect(trend.points.map(\.period.range.lowerBound.description) == [
            "2026-08-01",
            "2026-09-01",
            "2026-10-01"
        ])
        #expect(trend.points.map(\.income) == [200_000, 0, 250_000])
        #expect(trend.points.map(\.expense) == [230_000, 0, 980])
        #expect(trend.points.map(\.balance) == [-30000, 0, 249_020])
        #expect(trend.surplusCount == 2)
        #expect(trend.average == 73006)
        #expect(trend.peak == 250_000)
    }

    @Test
    func keepsLatestPeriodsUpToCount() throws {
        let entries = try (1...10).map { month in
            try Self.entry(.expense, month * 1000, on: String(format: "2026-%02d-05", month))
        }

        let trend = try ReviewBalanceTrend(
            entries: entries,
            period: Self.period(.month, on: "2026-10-12")
        )

        #expect(trend.points.map(\.expense) == [5000, 6000, 7000, 8000, 9000, 10000])
    }

    @Test
    func isEmptyWithOnlyOneRecordedPeriod() throws {
        let entries = try [Self.entry(.expense, 980, on: "2026-10-12")]
        let trend = try ReviewBalanceTrend(
            entries: entries,
            period: Self.period(.month, on: "2026-10-12")
        )

        #expect(trend.points.isEmpty)
        #expect(trend.average == 0)
    }

    @Test
    func followsScaleOfPeriod() throws {
        let entries = try [
            Self.entry(.expense, 3000, on: "2026-10-01"),
            Self.entry(.expense, 500, on: "2026-10-12")
        ]

        let trend = try ReviewBalanceTrend(
            entries: entries,
            period: Self.period(.week, on: "2026-10-12")
        )

        #expect(trend.points.map(\.period.range.lowerBound.description) == [
            "2026-09-27",
            "2026-10-04",
            "2026-10-11"
        ])
        #expect(trend.points.map(\.expense) == [3000, 0, 500])
    }
}

private extension ReviewBalanceTrendTests {
    static func period(
        _ scale: ReviewPeriod.Scale,
        on date: String
    ) throws -> ReviewPeriod {
        try ReviewPeriod(
            scale: scale,
            containing: #require(LocalDate(date)),
            monthStartDay: .first,
            weekStart: .sunday
        )
    }

    static func entry(
        _ type: Entry.Kind,
        _ amount: Int,
        on date: String
    ) throws -> Entry {
        let now = Date(timeIntervalSince1970: 1_791_000_000)

        return try Entry(
            type: type,
            amount: amount,
            date: #require(LocalDate(date)),
            categoryId: nil,
            walletId: Wallet.ID(),
            createdAt: now,
            updatedAt: now
        )
    }
}
