import Core
import FeatureModels
import Features
import Foundation
import Store
import Testing
import TestSupport

@MainActor
struct HomeModelTests {
    @Test
    func showsNoRecordsOnlyAfterListArrives() async throws {
        let setup = try await Setup()
        let model = HomeModel(parts: .system(setup.database), today: setup.today)
        let before = model.output.showsNoRecords

        await model.load()

        #expect(before == false)
        #expect(model.output.showsNoRecords)
    }

    @Test
    func sumsMonthTodayAndYesterday() async throws {
        let setup = try await Setup()
        try await setup.save(.expense, amount: 980, daysAgo: 0)
        try await setup.save(.expense, amount: 220, daysAgo: 0)
        try await setup.save(.expense, amount: 4500, daysAgo: 1)
        try await setup.save(.income, amount: 250_000, daysAgo: 2)
        try await setup.save(.expense, amount: 3000, daysAgo: 30)
        let model = HomeModel(parts: .system(setup.database), today: setup.today)

        await model.load()

        #expect(model.output.monthExpense == 5700)
        #expect(model.output.monthIncome == 250_000)
        #expect(model.output.todayExpense == 1200)
        #expect(model.output.yesterdayExpense == 4500)
        #expect(model.output.monthRangeText == "10/1〜10/31")
        #expect(model.output.headerText == "10/1〜10/31・あと 20 日")
    }

    @Test
    func sumsUpcomingRecurringExpense() async throws {
        let setup = try await Setup()
        try await setup.saveRecurring(amount: 4800, day: 5)
        try await setup.saveRecurring(amount: 78000, day: 27)
        let model = HomeModel(parts: .system(setup.database), today: setup.today)

        await model.load()

        #expect(model.output.recurringExpense == 82800)
        #expect(model.output.upcomingRecurringExpense == 78000)
        #expect(model.output.periodRecurrings.map(\.date.day) == [5, 27])
        #expect(model.output.periodRecurrings.map(\.status) == [.done, .upcoming])
    }

    @Test
    func marksAndRecordsMissingRecurring() async throws {
        let setup = try await Setup()
        try await setup.saveRecurring(amount: 4800, day: 5)
        try await setup.saveRecurring(amount: 78000, day: 27)
        let model = HomeModel(parts: .system(setup.database), today: setup.today)
        await model.load()
        let entry = try #require(model.output.periodRecurrings.first?.entry)

        try await setup.database.deleteEntry(
            entry.id,
            at: Date(timeIntervalSince1970: 1_791_000_000)
        )
        await model.load()

        #expect(model.output.periodRecurrings.map(\.status) == [.missing, .upcoming])
        #expect(model.output.paidRecurringExpense == 0)
        #expect(model.output.recurringExpense == 82800)

        let missing = try #require(model.output.periodRecurrings.first)
        await model.record(missing)
        await model.load()

        #expect(model.output.periodRecurrings.map(\.status) == [.done, .upcoming])
    }

    @Test
    func showsRemainingBudgetOfPeriod() async throws {
        let setup = try await Setup()
        try await setup.save(.expense, amount: 45000, daysAgo: 0)
        let model = HomeModel(parts: .system(setup.database), today: setup.today)
        let month = setup.today.yearMonth
        await model.load()
        let before = model.output.budgetUsage

        let task = Task {
            await model.run()
        }

        try await setup.database.setBudget(120_000, for: nil, from: month)

        await ObservationWait.until {
            model.output.budgetUsage != nil
        }

        task.cancel()

        #expect(before == nil)
        #expect(model.output.budgetUsage?.remaining == 75000)
    }

    @Test
    func swapsMiddleFigureByBudget() async throws {
        let setup = try await Setup()
        try await setup.save(.expense, amount: 980, daysAgo: 0)
        try await setup.save(.expense, amount: 4500, daysAgo: 1)
        let model = HomeModel(parts: .system(setup.database), today: setup.today)
        await model.load()

        #expect(model.output.budgetUsage == nil)
        #expect(model.output.middleTitle == "昨日の支出")
        #expect(model.output.middleAmount == 4500)

        let task = Task {
            await model.run()
        }

        try await setup.database.setBudget(120_000, for: nil, from: setup.today.yearMonth)

        await ObservationWait.until {
            model.output.budgetUsage != nil
        }

        task.cancel()

        #expect(model.output.middleTitle == "今月の支出")
        #expect(model.output.middleAmount == 5480)
    }

    @Test
    func listsRecentEntriesNewestFirst() async throws {
        let setup = try await Setup()

        for daysAgo in 0..<7 {
            let amount = 100 + daysAgo
            let memo = "メモ\(daysAgo)"
            try await setup.save(.expense, amount: amount, daysAgo: daysAgo, memo: memo)
        }

        let model = HomeModel(parts: .system(setup.database), today: setup.today)

        await model.load()
        let rows = model.output.recentRows
        let days = model.output.recentDays
        let titles = ["今日 10/12（月）", "昨日 10/11（日）", "10/10（土）", "10/9（金）", "10/8（木）"]

        #expect(rows.count == HomeModel.recentLimit)
        #expect(rows.map(\.amount) == [100, 101, 102, 103, 104])
        #expect(rows.first?.title == "メモ0")
        #expect(rows.first?.detail == "食費・財布")
        #expect(days.map(\.title) == titles)
    }

    @Test
    func keepsCategoryAsTitleOfRecentEntryWithoutMemo() async throws {
        let setup = try await Setup()

        try await setup.save(.expense, amount: 100, daysAgo: 0)

        let model = HomeModel(parts: .system(setup.database), today: setup.today)

        await model.load()
        let row = try #require(model.output.recentRows.first)

        #expect(row.title == "食費")
        #expect(row.detail == "財布")
    }
}

extension HomeModelTests {
    struct Setup {
        let database: AppDatabase
        let today: LocalDate
    }
}

extension HomeModelTests.Setup {
    init() async throws {
        let database = try AppDatabase.inMemory()
        let today = try #require(LocalDate("2026-10-12"))

        try database.insertDefaultsIfEmpty(at: Date())

        self.init(
            database: database,
            today: today
        )
    }

    func saveRecurring(
        amount: Int,
        day: Int
    ) async throws {
        let options = try await database.entryOptions()
        let start = try #require(LocalDate("2026-10-01"))

        let draft = RecurringDraft(
            type: .expense,
            amount: amount,
            categoryId: options.expenseCategories.first?.id,
            walletId: options.wallets.first?.id,
            frequency: .monthly,
            month: 1,
            day: day,
            startDate: start
        )

        _ = try await database.saveRecurring(draft, today: today, at: Date())
    }

    func save(
        _ type: Entry.Kind,
        amount: Int,
        daysAgo: Int,
        memo: String = ""
    ) async throws {
        let options = try await database.entryOptions()
        let categories = type == .income ? options.incomeCategories : options.expenseCategories
        let offset = TimeInterval(daysAgo)
        let createdAt = Date(timeIntervalSince1970: 1_791_000_000 - offset)
        let date = today.adding(days: -daysAgo)

        let draft = EntryDraft(
            type: type,
            amount: amount,
            date: date,
            categoryId: categories.first?.id,
            walletId: options.wallets[0].id,
            memo: memo
        )

        try await database.saveEntry(draft, at: createdAt)
    }
}
