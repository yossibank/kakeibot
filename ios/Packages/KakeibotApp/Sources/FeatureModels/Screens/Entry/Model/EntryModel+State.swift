import Core
import Observation

public extension EntryModel {
    enum Deck: Hashable, Sendable {
        case category
        case transfer
        case amount
        case fee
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
    @Observable
    final class State: NoticesHolding {
        public var fields: Fields
        public var presented: Presented

        public let notices: Notices
        public let task = ModelTask()

        public internal(set) var outcome = ScreenOutcome<Outcome>()
        public internal(set) var closing = Closing()
        public internal(set) var payment: Payment
        public internal(set) var category = CategoryChoice()
        public internal(set) var keypad = Keypad()
        public internal(set) var items = Items()

        init(
            type: Entry.Kind,
            date: LocalDate,
            wait: ScreenWait
        ) {
            self.notices = Notices(wait: wait)
            self.fields = Fields(type: type)
            self.presented = Presented(screen: Screen(deck: EntryModel.Deck.start(for: type)))
            self.payment = Payment(date: date)
        }
    }
}

public extension EntryModel.Deck {
    static func fields(for type: Entry.Kind) -> [Self] {
        switch type {
        case .transfer: [.transfer, .fee, .date, .amount]
        case .expense, .income: [.category, .wallet(.source), .date, .amount]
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
    var sheet: EntryModel.Sheet? {
        presented.overlay.current?.sheet
    }

    var menuCategory: EntryCategory? {
        presented.overlay.current?.menuCategory
    }
}

extension EntryModel.State {
    func show(_ next: EntryModel.Deck) {
        let isNew = next != presented.screen.deck
        let type = fields.type

        presented.screen.isForward = next.order(for: type) >= presented.screen.deck.order(for: type)
        presented.screen.deck = next

        if isNew, case .wallet = next {
            presented.screen.wallets = EntryModel.WalletDeck()
        }

        enter(next == .fee ? .fee : .amount)
    }

    func place(_ deck: EntryModel.Deck) {
        if presented.screen.deck != deck {
            presented.screen.deck = deck
        }
    }

    func resetDeck() {
        presented.screen.deck = EntryModel.Deck.start(for: fields.type)
        enter(.amount)
    }

    func showCategoryPage(_ page: Int?) {
        if presented.screen.categoryPage != page {
            presented.screen.categoryPage = page
        }
    }

    func closeSheet() {
        if let sheet = presented.overlay.current?.sheet {
            presented.overlay.close(.sheet(sheet))
        }
    }

    func editMemo(_ isEditing: Bool) {
        if presented.screen.isEditingMemo != isEditing {
            presented.screen.isEditingMemo = isEditing
        }
    }

    func openMenu(for category: EntryCategory) {
        presented.overlay.show(.menu(category))
    }

    func closeMenu() {
        if let category = presented.overlay.current?.menuCategory {
            presented.overlay.close(.menu(category))
        }
    }

    func toggleWalletEditing() {
        presented.screen.wallets.isEditing.toggle()
    }

    func openBills(_ isOpen: Bool) {
        if presented.screen.wallets.isBillOpen != isOpen {
            presented.screen.wallets.isBillOpen = isOpen
        }
    }

    func showBills(_ isShown: Bool) {
        if presented.screen.wallets.isBillShown != isShown {
            presented.screen.wallets.isBillShown = isShown
        }
    }

    func open(_ sheet: EntryModel.Sheet) {
        presented.overlay.show(.sheet(sheet))
        presented.screen.reloadsWallets = sheet.isWallet
    }

    func confirmDiscard() {
        presented.overlay.show(.discard)
    }

    func setDate(_ date: LocalDate) {
        payment.setDate(date)
    }

    func setDestination(_ id: Wallet.ID?) {
        payment.toWalletId = id
    }

    func setCategory(_ id: EntryCategory.ID?) {
        category.select(id)
    }

    func toggleTag(_ id: EntryTag.ID) {
        category.toggleTag(id)
    }

    func press(_ key: AmountCalculator.Key) {
        keypad.press(key)
    }

    func enter(_ target: EntryModel.KeypadTarget) {
        keypad.target = fields.type == .transfer ? target : .amount
    }

    func setFee(_ amount: Int) {
        keypad.setFee(amount)
    }

    func setWallet(
        _ id: Wallet.ID?,
        offering categories: [EntryCategory],
        allCategories: [EntryCategory],
        allTags: [EntryTag]
    ) {
        guard payment.setWallet(id),
              let categoryId = category.id,
              let current = allCategories.first(where: { $0.id == categoryId }),
              !categories.contains(where: { $0.id == categoryId })
        else {
            return
        }

        let tagName = allTags.first { $0.id == category.tagId }?.name
        let fitted = categories.first { $0.name == current.name } ?? categories.first

        category.select(fitted?.id)
        category.tagId = category.tags(in: allTags).first { $0.name == tagName }?.id
    }

    func clearForNext() {
        keypad = EntryModel.Keypad()
        fields.memo = ""
        items = EntryModel.Items()
        category.tagId = nil
        payment.billMonth = nil
        fields.filled = EntryModel.Filled()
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
