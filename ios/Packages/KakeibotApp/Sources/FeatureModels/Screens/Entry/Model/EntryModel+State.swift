import Core
import Observation

public extension EntryModel {
    enum Deck: Hashable, Sendable {
        case category
        case transfer
        case amount
        case fee
        case refund
        case wallet(WalletRole)
        case date
    }

    struct WalletDeck: Equatable, Sendable {
        public internal(set) var isEditing = false
        public internal(set) var isBillOpen = false
        public internal(set) var isBillShown = false
    }

    struct Closing: Equatable, Sendable {
        public private(set) var hasBegun = false

        public init() {}
    }

    enum Outcome: Hashable, Sendable {
        case ready(isFirst: Bool)
        case closed(EntryChange)
        case continued(EntryChange)
        case categoryMoved
        case categoryAdded
        case walletChosen
    }

    @MainActor
    struct Notices: ScreenNotices {
        public let error: ErrorNotice
        public let deletion: UndoNotice<Deletion>
        public let hiddenCategory: UndoNotice<HiddenCategory>

        init(wait: ScreenWait) {
            self.error = ErrorNotice(wait: wait)
            self.deletion = UndoNotice(wait: wait)
            self.hiddenCategory = UndoNotice(wait: wait)
        }
    }

    @MainActor
    struct Submodels {
        public let items: EntryItemListModel
        public let payment: EntryPaymentModel
    }

    @MainActor
    @Observable
    final class State: NoticesHolding {
        public var fields: Fields
        public var presented: Presented

        public let notices: Notices
        public let task = ModelTask()
        public let submodels: Submodels

        public internal(set) var outcome = ScreenOutcome<Outcome>()
        public internal(set) var closing = Closing()
        public internal(set) var category = CategoryChoice()
        public internal(set) var keypad = Keypad()

        init(
            type: Entry.Kind,
            date: LocalDate,
            input: EntryModel.Input,
            parts: ScreenParts
        ) {
            let notices = Notices(wait: parts.wait)
            let items = EntryItemListModel(parts: parts, error: notices.error)

            self.notices = notices

            self.submodels = Submodels(
                items: items,
                payment: EntryPaymentModel(input: input, date: date)
            )

            self.fields = Fields(type: type)
            self.presented = Presented(screen: Screen(deck: EntryModel.Deck.start(for: type)))
        }
    }

    enum Sheet: Hashable, Identifiable, Sendable {
        case newWallet(WalletRole)
        case editWallet(Wallet.ID)
        case items
        case newItem
        case newCategory
        case editCategory(EntryCategory)
        case addTag(EntryCategory)
        case newTemplate
        case categories
    }

    enum Overlay: Hashable, Sendable {
        case sheet(Sheet)
        case discard
        case menu(EntryCategory)
    }

    struct Presented: ScreenEditable {
        public var overlay = Shown<Overlay>()

        public internal(set) var screen: Screen
    }

    struct Screen: Equatable, Sendable {
        public internal(set) var categoryPage: Int? = 0
        public internal(set) var wallets = WalletDeck()
        public internal(set) var deck: Deck
        public internal(set) var isForward = true
        public internal(set) var isEditingMemo = false

        var addedWallet: AddedWallet?
        var reloadsWallets = false

        init(deck: Deck) {
            self.deck = deck
        }
    }
}

public extension EntryModel.Deck {
    var keypadTarget: EntryModel.KeypadTarget {
        switch self {
        case .fee: .fee
        case .refund: .refund
        default: .amount
        }
    }

    static func fields(for type: Entry.Kind) -> [Self] {
        switch type {
        case .transfer: [.transfer, .fee, .date, .amount]
        case .expense: [.category, .wallet(.source), .date, .amount, .refund]
        case .income: [.category, .wallet(.source), .date, .amount]
        }
    }

    static func start(for type: Entry.Kind) -> Self {
        type == .transfer ? .transfer : .category
    }

    func field(for type: Entry.Kind) -> Self {
        switch (self, type) {
        case (.wallet, .transfer): .transfer
        default: self
        }
    }

    func order(for type: Entry.Kind) -> Int {
        let target = field(for: type)
        return Self.fields(for: type).firstIndex(of: target) ?? 0
    }
}

public extension EntryModel.State {
    var receipt: EntryItemListModel.Receipt {
        submodels.items.state.receipt
    }

    var payment: EntryPaymentModel.Payment {
        submodels.payment.state.payment
    }

    var sheet: EntryModel.Sheet? {
        presented.overlay.current?.sheet
    }

    var menuCategory: EntryCategory? {
        presented.overlay.current?.menuCategory
    }
}

public extension EntryModel.Closing {
    mutating func begin() {
        hasBegun = true
    }

    mutating func cancel() {
        hasBegun = false
    }
}

public extension EntryModel.Overlay {
    var sheet: EntryModel.Sheet? {
        if case let .sheet(sheet) = self {
            sheet
        } else {
            nil
        }
    }

    var menuCategory: EntryCategory? {
        if case let .menu(category) = self {
            category
        } else {
            nil
        }
    }
}

public extension EntryModel.Sheet {
    var id: Self {
        self
    }
}

extension EntryModel.Sheet {
    var isWallet: Bool {
        switch self {
        case .newWallet, .editWallet: true
        default: false
        }
    }
}
