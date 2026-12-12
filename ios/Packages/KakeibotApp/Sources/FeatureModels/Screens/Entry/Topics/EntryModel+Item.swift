import Core
import Foundation
import Observation

public extension EntryModel {
    func newItemModel(isSlipOpen: Bool = false) -> EntryItemModel {
        EntryItemModel(entry: output, isSlipOpen: isSlipOpen, wait: dependencies.wait)
    }

    func addItem(
        name: String,
        quantity: Int = 1,
        amount: Int,
        taxRate: EntryItem.TaxRate? = nil
    ) {
        let draft = EntryItem.Draft(
            name: name,
            quantity: quantity,
            amount: amount,
            taxRate: taxRate
        )

        changeItems {
            $0.add(draft)
        }
    }

    func updateItem(
        at index: Int,
        name: String,
        quantity: Int = 1,
        amount: Int,
        taxRate: EntryItem.TaxRate? = nil
    ) {
        guard state.receipt.hasItem(at: index) else {
            return
        }

        let draft = EntryItem.Draft(
            name: name,
            quantity: quantity,
            amount: amount,
            taxRate: taxRate
        )

        changeItems {
            $0.update(at: index, to: draft)
        }
    }

    func removeItem(at index: Int) -> EntryItemListModel.RemovedItem? {
        guard state.receipt.hasItem(at: index) else {
            return nil
        }

        return changeItems {
            $0.remove(at: index)
        }
    }

    func restoreItem(_ removed: EntryItemListModel.RemovedItem) {
        changeItems {
            $0.restore(removed)
        }
    }

    func setTaxIncluded(_ isIncluded: Bool) {
        changeItems {
            $0.setTaxIncluded(isIncluded)
        }
    }

    func adjustToItems() {
        guard state.receipt.canAdjust else {
            return
        }

        state.keypad.setAmount(state.receipt.totals.total)
    }

    @discardableResult
    func apply(_ reading: ReceiptReading) async -> Bool {
        let items = state.submodels.items
        let store = reading.store?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        let names = await items.rememberedNames(at: store)
        let renamed = reading.renamed(by: names)
        var setsAmount = false

        items.take(renamed, from: store)

        let adjusts = !renamed.items.isEmpty && state.receipt.canAdjust

        if let total = renamed.total,
           (1...AmountCalculator.maxValue).contains(total) {
            state.keypad.setAmount(total)
            setsAmount = true
        } else if adjusts {
            adjustToItems()
            setsAmount = state.receipt.totals.total > 0
        }

        if let date = renamed.date {
            setDate(date)
        }

        if !store.isEmpty {
            state.fields.store = store
        }

        return setsAmount
    }
}

extension EntryModel {
    func finishReceipt() async {
        if output.showsItems {
            await state.submodels.items.finishReceipt()
        } else {
            state.submodels.items.dropReading()
        }
    }
}

private extension EntryModel {
    func changeItems<Result>(_ change: (EntryItemListModel) -> Result) -> Result {
        let amount = state.keypad.calculator.amount
        let follows = amount == 0 || amount - state.receipt.totals.total == 0
        let result = change(state.submodels.items)

        if follows {
            adjustToItems()
        }

        return result
    }
}

public extension EntryModel.Output {
    var items: EntryItemListModel.Output {
        state.submodels.items.output
    }

    var showsItems: Bool {
        state.fields.type != .transfer
    }

    var itemAdjustment: Int {
        amount - state.receipt.totals.total
    }

    var hasItemAdjustment: Bool {
        !state.receipt.list.isEmpty && itemAdjustment != 0
    }

    var showsReceipt: Bool {
        showsItems && state.keypad.target == .amount
    }

    var suspectItemIndices: Set<Int> {
        let items = state.receipt.list

        guard items.contains(where: { $0.readName != nil }) else {
            return []
        }

        return Set(ReceiptSuspect.indices(of: items, difference: itemAdjustment))
    }
}
