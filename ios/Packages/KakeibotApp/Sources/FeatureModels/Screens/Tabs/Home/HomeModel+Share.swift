import Core

public extension HomeModel {
    static let shareLimit = 4
}

public extension HomeModel.Output {
    var monthShares: [HomeShare] {
        guard let list = input.list.value else {
            return []
        }

        let expense = ReviewSummary(entries: list.entries, in: period).expense

        let shares = expense.byCategory
            .compactMap { id, amount in
                list.categories[id].map { category in
                    HomeShare(
                        id: id,
                        name: category.name,
                        icon: list.icons[category.iconId],
                        amount: amount,
                        ratio: Self.shareRatio(of: amount, in: expense.total)
                    )
                }
            }
            .sorted { $0.amount > $1.amount }

        return Self.foldedShares(shares, total: expense.total)
    }
}

private extension HomeModel.Output {
    static func shareRatio(
        of amount: Int,
        in total: Int
    ) -> Double {
        total > 0 ? Double(amount) / Double(total) : 0
    }

    static func foldedShares(
        _ shares: [HomeShare],
        total: Int
    ) -> [HomeShare] {
        guard shares.count > HomeModel.shareLimit else {
            return shares
        }

        let head = shares.prefix(HomeModel.shareLimit - 1)
        let rest = shares.dropFirst(HomeModel.shareLimit - 1).reduce(0) { $0 + $1.amount }

        let others = HomeShare(
            id: nil,
            name: "そのほか",
            icon: nil,
            amount: rest,
            ratio: shareRatio(of: rest, in: total)
        )

        return head + [others]
    }
}
