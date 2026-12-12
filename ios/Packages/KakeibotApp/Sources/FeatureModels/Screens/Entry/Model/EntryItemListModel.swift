import Core
import Observation
import Store

@MainActor
@Observable
public final class EntryItemListModel {
    public let state: State
    public let input: Input
    public let output: Output

    let dependencies: ScreenParts

    init(
        parts: ScreenParts,
        error: ErrorNotice
    ) {
        let state = State(error: error)
        let input = Input()

        self.state = state
        self.input = input
        self.output = Output(input: input, state: state)
        self.dependencies = parts
    }
}

extension EntryItemListModel {
    func load() async throws {
        let database = dependencies.database
        let limit = Self.recentNameLimit

        input.recentNames = try await database.recentItemNames(limit: limit)
        input.frequentNames = try await database.frequentItemNames(limit: limit)
        input.taxRates = try await database.itemTaxRates(limit: Self.taxRateLimit)
        input.readings = EntryModel.readings(of: input.recentNames)
        input.receiptSavedCount = try await database.setting(.receiptSavedCount)
        input.receiptGuideHidden = try await database.setting(.receiptGuideHidden)
        input.swipeShown = try await database.setting(.itemSwipeShown)
    }

    func load(_ entry: Entry) async throws {
        let items = try await dependencies.database.entryItems(of: entry.id)
        state.receipt.list = items.map(EntryItem.Draft.init)
        state.receipt.taxIncluded = entry.taxIncluded
    }

    func clear() {
        state.receipt = Receipt()
    }

    func add(_ item: EntryItem.Draft) {
        state.receipt.list.append(item)
    }

    func update(
        at index: Int,
        to item: EntryItem.Draft
    ) {
        state.receipt.list[index].name = item.name
        state.receipt.list[index].quantity = item.quantity
        state.receipt.list[index].amount = item.amount
        state.receipt.list[index].taxRate = item.taxRate
    }

    func remove(at index: Int) -> RemovedItem {
        RemovedItem(index: index, item: state.receipt.list.remove(at: index))
    }

    func restore(_ removed: RemovedItem) {
        let index = min(removed.index, state.receipt.list.count)
        state.receipt.list.insert(removed.item, at: index)
    }

    func setTaxIncluded(_ isIncluded: Bool) {
        state.receipt.taxIncluded = isIncluded
    }

    func markSwipeShown() async {
        input.swipeShown = true

        do {
            try await dependencies.database.setSetting(.itemSwipeShown, to: true)
        } catch {
            state.notices.report(error)
        }
    }
}
