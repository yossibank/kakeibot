import Core
import Observation

public extension EntryItemModel {
    enum Target: Hashable, Sendable {
        case unit
        case quantity
    }

    enum Overlay: Hashable, Sendable {
        case help
        case discard
    }

    enum Step: Int, Hashable, Sendable {
        case name
        case amount
    }

    enum ScrollTarget: Hashable, Sendable {
        case row(Int)
        case live
    }

    struct Editing: Equatable, Sendable {
        public let index: Int

        let item: EntryItem.Draft
    }

    struct Draft: Equatable, Sendable {
        public var name = ""
        public var target: Target = .unit

        public private(set) var taxRate: EntryItem.TaxRate?
        public private(set) var unit = AmountCalculator()
        public private(set) var quantity = AmountCalculator(amount: 1)
        public private(set) var isDiscount = false
        public private(set) var editing: Editing?

        private(set) var startingTaxRate: EntryItem.TaxRate?
        private(set) var hasChosenTaxRate = false

        init(taxRate: EntryItem.TaxRate? = nil) {
            self.taxRate = taxRate
            self.startingTaxRate = taxRate
        }

        init(
            editing item: EntryItem.Draft,
            at index: Int
        ) {
            let price = EntryItemListModel.unitPrice(of: item)

            self.name = item.name
            self.taxRate = item.taxRate
            self.unit = AmountCalculator(amount: abs(price.unit))
            self.quantity = AmountCalculator(amount: price.quantity)
            self.isDiscount = item.amount < 0
            self.editing = Editing(index: index, item: item)
        }
    }

    struct Fields: ScreenEditable {
        public var draft = Draft()
    }

    struct Presented: ScreenEditable {
        public var overlay = Shown<Overlay>()
        public var row = Shown<Int>()
        public var isBreakdownOpen = false

        public internal(set) var isNameSubmitted = false
        public internal(set) var keyboardRound = 0
        public internal(set) var closedRound = 0
        public internal(set) var isSlipOpen: Bool
        public internal(set) var step: Step = .name
        public internal(set) var cancelled: [EntryItemListModel.RemovedItem] = []
        public internal(set) var struckRow: Int?

        var rowKeys: [Int]
        var nextRowKey: Int

        init(
            isSlipOpen: Bool,
            rowCount: Int
        ) {
            self.isSlipOpen = isSlipOpen
            self.rowKeys = Array(0..<rowCount)
            self.nextRowKey = rowCount
        }
    }

    @MainActor
    struct Notices {
        public let added: TimedNotice<Int>
        public let swipeHint: TimedNotice<Int>

        init(wait: ScreenWait) {
            self.added = TimedNotice(wait: wait, duration: EntryItemModel.addedDuration)
            self.swipeHint = TimedNotice(wait: wait, duration: EntryItemModel.swipeHintDuration)
        }
    }

    @MainActor
    @Observable
    final class State {
        public var fields = Fields()
        public var presented: Presented

        public let notices: Notices

        public internal(set) var outcome = ScreenOutcome<ScrollTarget>()

        init(
            isSlipOpen: Bool,
            rowCount: Int,
            wait: ScreenWait
        ) {
            self.presented = Presented(isSlipOpen: isSlipOpen, rowCount: rowCount)
            self.notices = Notices(wait: wait)
        }
    }
}

public extension EntryItemModel.Draft {
    var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var quantityValue: Int {
        max(1, quantity.amount)
    }

    var lineQuantity: Int {
        keptItem?.quantity ?? quantityValue
    }

    var lineAmount: Int {
        let sign = isDiscount ? -1 : 1
        return keptItem?.amount ?? sign * unit.amount * quantityValue
    }

    var canSubmit: Bool {
        guard !trimmedName.isEmpty else {
            return false
        }

        return keptItem != nil || (unit.amount > 0 && abs(lineAmount) <= AmountCalculator.maxValue)
    }

    var activeCalculator: AmountCalculator {
        target == .unit ? unit : quantity
    }

    var lineItem: EntryItem.Draft {
        EntryItem.Draft(
            name: trimmedName,
            quantity: lineQuantity,
            amount: lineAmount,
            taxRate: taxRate
        )
    }

    var hasPrice: Bool {
        keptItem != nil || unit.amount > 0
    }

    var followsSavedTaxRate: Bool {
        editing == nil && !hasChosenTaxRate && !isDiscount
    }

    func isEditing(_ index: Int) -> Bool {
        editing?.index == index
    }

    mutating func press(_ key: AmountCalculator.Key) {
        switch target {
        case .unit: unit.press(key)
        case .quantity: quantity.press(key)
        }
    }

    mutating func chooseTaxRate(_ rate: EntryItem.TaxRate?) {
        taxRate = rate
        hasChosenTaxRate = true
    }

    mutating func followTaxRate(_ rate: EntryItem.TaxRate?) {
        taxRate = rate
    }

    mutating func toggleDiscount() {
        isDiscount.toggle()
    }

    mutating func setQuantity(_ value: Int) {
        quantity = AmountCalculator(amount: max(1, value))
    }

    mutating func shiftEditing(afterRemoving index: Int) {
        if let editing,
           editing.index > index {
            self.editing = EntryItemModel.Editing(index: editing.index - 1, item: editing.item)
        }
    }

    mutating func shiftEditing(afterRestoring index: Int) {
        if let editing,
           index <= editing.index {
            self.editing = EntryItemModel.Editing(index: editing.index + 1, item: editing.item)
        }
    }
}

private extension EntryItemModel.Draft {
    var keptItem: EntryItem.Draft? {
        guard let item = editing?.item else {
            return nil
        }

        let price = EntryItemListModel.unitPrice(of: item)
        let shownUnit = AmountCalculator(amount: abs(price.unit)).amount
        let shownQuantity = AmountCalculator(amount: price.quantity).amount

        guard
            unit.amount == shownUnit,
            quantity.amount == shownQuantity,
            isDiscount == (item.amount < 0)
        else {
            return nil
        }

        return item
    }
}
