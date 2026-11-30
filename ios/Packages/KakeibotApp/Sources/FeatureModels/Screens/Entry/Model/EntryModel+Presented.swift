import Core
import Observation

public extension EntryModel {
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
