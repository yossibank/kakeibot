import Core

public extension HomeModel.Output {
    var rewardBalance: Int {
        input.rewardBank?.balance ?? 0
    }

    var rewardGoal: RewardGoal? {
        input.rewardBank?.waitingGoals.first
    }

    var rewardProgress: Double {
        guard
            let bank = input.rewardBank,
            let goal = rewardGoal
        else {
            return 0
        }

        return bank.progress(to: goal)
    }

    var rewardNote: String {
        guard
            let bank = input.rewardBank,
            let goal = rewardGoal
        else {
            return "目標を決めると、ここに残りが出ます"
        }

        let remaining = bank.remaining(to: goal)

        guard remaining > 0 else {
            return "\(goal.name)を買えます"
        }

        return "\(goal.name)まで、あと \(Yen.text(remaining))"
    }
}
