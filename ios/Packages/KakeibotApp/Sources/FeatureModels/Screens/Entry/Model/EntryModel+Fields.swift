import Core
import Observation

public extension EntryModel {
    struct CategoryChoice: Equatable {
        public internal(set) var tagId: EntryTag.ID?

        public private(set) var id: EntryCategory.ID?

        private(set) var byType: [Entry.Kind: EntryCategory.ID] = [:]
    }

    enum KeypadTarget: Hashable {
        case amount
        case fee
        case refund
    }

    struct Keypad: Equatable {
        public internal(set) var calculator = AmountCalculator()
        public internal(set) var feeCalculator = AmountCalculator()
        public internal(set) var refundCalculator = AmountCalculator()
        public internal(set) var target: KeypadTarget = .amount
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

public extension EntryModel.Keypad {
    var active: AmountCalculator {
        switch target {
        case .amount: calculator
        case .fee: feeCalculator
        case .refund: refundCalculator
        }
    }
}

extension EntryModel.Keypad {
    mutating func press(_ key: AmountCalculator.Key) {
        switch target {
        case .amount: calculator.press(key)
        case .fee: feeCalculator.press(key)
        case .refund: refundCalculator.press(key)
        }
    }

    mutating func setAmount(_ amount: Int) {
        calculator = AmountCalculator(amount: amount)
    }

    mutating func setFee(_ amount: Int) {
        feeCalculator = AmountCalculator(amount: amount)
    }

    mutating func setRefund(_ amount: Int) {
        refundCalculator = AmountCalculator(amount: amount)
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
