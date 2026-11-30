import Core
import Observation

public extension EntryModel {
    struct Payment: Equatable {
        public internal(set) var toWalletId: Wallet.ID?
        public internal(set) var billMonth: YearMonth?

        public private(set) var date: LocalDate
        public private(set) var walletId: Wallet.ID?

        init(date: LocalDate) {
            self.date = date
        }
    }

    struct CategoryChoice: Equatable {
        public internal(set) var tagId: EntryTag.ID?

        public private(set) var id: EntryCategory.ID?

        private(set) var byType: [Entry.Kind: EntryCategory.ID] = [:]
    }

    enum KeypadTarget: Hashable {
        case amount
        case fee
    }

    struct Keypad: Equatable {
        public internal(set) var calculator = AmountCalculator()
        public internal(set) var feeCalculator = AmountCalculator()
        public internal(set) var target: KeypadTarget = .amount
    }

    struct Items: Equatable {
        public internal(set) var list: [EntryItem.Draft] = []
        public internal(set) var taxIncluded = false

        var receiptStore: String?
        var isReceiptRead = false
    }

    struct Fields: ScreenEditable {
        public var memo = ""

        public internal(set) var type: Entry.Kind
        public internal(set) var filled = Filled()
    }

    struct Filled: Equatable, Sendable {
        public internal(set) var voice: VoiceFilled?

        var templateId: EntryTemplate.ID?
    }
}

public extension EntryModel.Items {
    var totals: EntryItemTotal {
        EntryItemTotal(list, taxIncluded: taxIncluded)
    }

    func hasItem(at index: Int) -> Bool {
        list.indices.contains(index)
    }
}

extension EntryModel.Items {
    var canAdjust: Bool {
        (0...AmountCalculator.maxValue).contains(totals.total)
    }

    mutating func forgetReadNames() {
        for index in list.indices {
            list[index].readName = nil
        }
    }
}

public extension EntryModel.Keypad {
    var active: AmountCalculator {
        target == .fee ? feeCalculator : calculator
    }
}

extension EntryModel.Keypad {
    mutating func press(_ key: AmountCalculator.Key) {
        switch target {
        case .amount: calculator.press(key)
        case .fee: feeCalculator.press(key)
        }
    }

    mutating func setAmount(_ amount: Int) {
        calculator = AmountCalculator(amount: amount)
    }

    mutating func setFee(_ amount: Int) {
        feeCalculator = AmountCalculator(amount: amount)
    }
}

extension EntryModel.CategoryChoice {
    mutating func select(_ id: EntryCategory.ID?) {
        guard id != self.id else {
            return
        }

        self.id = id
        tagId = nil
    }

    mutating func toggleTag(_ id: EntryTag.ID) {
        tagId = tagId == id ? nil : id
    }

    mutating func remember(for type: Entry.Kind) {
        byType[type] = id
    }

    func tags(in allTags: [EntryTag]) -> [EntryTag] {
        allTags.filter { tag in
            tag.categoryId == id
                && (tag.archivedAt == nil || tag.id == tagId)
        }
    }
}

extension EntryModel.Payment {
    mutating func setDate(_ date: LocalDate) {
        guard date != self.date else {
            return
        }

        self.date = date
        billMonth = nil
    }

    mutating func setWallet(_ id: Wallet.ID?) -> Bool {
        guard id != walletId else {
            return false
        }

        walletId = id
        billMonth = nil

        return true
    }
}

public extension EntryModel.Fields {
    var store: String {
        get {
            memoLines[0]
        }
        set {
            var lines = memoLines
            lines[0] = newValue.replacingOccurrences(of: "\n", with: " ")
            memo = lines.joined(separator: "\n")
        }
    }
}

private extension EntryModel.Fields {
    var memoLines: [String] {
        memo.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
    }
}
