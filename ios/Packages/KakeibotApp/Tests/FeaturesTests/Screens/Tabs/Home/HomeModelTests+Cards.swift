import Core
import FeatureModels
import Foundation
import Store
import Testing
import TestSupport

extension HomeModelTests {
    @Test
    func listsWalletBalancesOfToday() async throws {
        let setup = try await Setup()
        try await setup.save(.expense, amount: 980, daysAgo: 0)
        let model = HomeModel(parts: .system(setup.database), today: setup.today)

        await model.load()
        let wallet = try #require(model.output.walletBalances.first)

        #expect(model.output.walletBalances.count <= HomeModel.walletLimit)
        #expect(wallet.name == "財布")
        #expect(wallet.balance == -980)
    }

    @Test
    func sharesMonthExpenseByCategory() async throws {
        let setup = try await Setup()
        try await setup.save(.expense, amount: 3000, daysAgo: 0)
        try await setup.save(.income, amount: 250_000, daysAgo: 0)
        let model = HomeModel(parts: .system(setup.database), today: setup.today)

        await model.load()
        let share = try #require(model.output.monthShares.first)

        #expect(model.output.monthShares.count == 1)
        #expect(share.name == "食費")
        #expect(share.amount == 3000)
        #expect(share.ratio == 1)
    }

    @Test
    func sumsExpenseOfEachWeekday() async throws {
        let setup = try await Setup()
        try await setup.save(.expense, amount: 500, daysAgo: 0)
        try await setup.save(.expense, amount: 200, daysAgo: 1)
        try await setup.save(.expense, amount: 300, daysAgo: 2)
        let model = HomeModel(parts: .system(setup.database), today: setup.today)

        await model.load()
        let days = model.output.weekDays

        #expect(days.map(\.amount) == [200, 500, 0, 0, 0, 0, 0])
        #expect(days.map(\.isToday) == [false, true, false, false, false, false, false])
        #expect(days.map(\.isAhead) == [false, false, true, true, true, true, true])
        #expect(model.output.weekTotal == 700)
    }

    @Test
    func asksForGoalWithoutRewardBank() async throws {
        let setup = try await Setup()
        let model = HomeModel(parts: .system(setup.database), today: setup.today)

        await model.load()

        #expect(model.output.rewardBalance == 0)
        #expect(model.output.rewardGoal == nil)
        #expect(model.output.rewardNote == "目標を決めると、ここに残りが出ます")
    }

    @Test
    func showsRemainingToRewardGoal() async throws {
        let setup = try await Setup()
        try await setup.saveReward(amount: 500)
        try await setup.saveRewardGoal(target: 2000)

        let model = try await setup.runningModel()

        #expect(model.output.rewardBalance == 500)
        #expect(model.output.rewardProgress == 0.25)
        #expect(model.output.rewardNote == "新しい靴まで、あと \(Yen.text(1500))")
    }

    @Test
    func tellsRewardGoalIsReached() async throws {
        let setup = try await Setup()
        try await setup.saveReward(amount: 1000)
        try await setup.saveRewardGoal(target: 1000)

        let model = try await setup.runningModel()

        #expect(model.output.rewardProgress == 1)
        #expect(model.output.rewardNote == "新しい靴を買えます")
    }
}

private extension HomeModelTests.Setup {
    func saveReward(amount: Int) async throws {
        let icon = IconDraft(mark: .glyph(.giftbox), color: "#E07A5F")
        let draft = RewardRuleDraft(name: "自炊した日", amount: amount, icon: icon)
        let rule = try await database.save(draft, at: Date())

        try await database.setReward(rule.id, isAchieved: true, on: today, at: Date())
    }

    func saveRewardGoal(target: Int) async throws {
        let draft = RewardGoalDraft(name: "新しい靴", targetAmount: target)
        _ = try await database.saveRewardGoal(draft, at: Date())
    }

    @MainActor
    func runningModel() async throws -> HomeModel {
        let model = HomeModel(parts: .system(database), today: today)

        let task = Task {
            await model.run()
        }

        await ObservationWait.until {
            model.output.rewardGoal != nil
        }

        task.cancel()

        return model
    }
}
