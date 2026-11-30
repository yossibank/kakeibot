import Core
import Foundation
import Observation
import Store

@MainActor
@Observable
public final class EntryModel: ScreenPerforming {
    public let state: State
    public let input: Input
    public let output: Output

    let dependencies: ScreenParts

    public init(
        parts: ScreenParts,
        editing id: Entry.ID? = nil,
        date: LocalDate,
        type: Entry.Kind = .expense,
        template: EntryTemplate? = nil
    ) {
        let state = State(
            type: type,
            date: date,
            wait: parts.wait
        )

        let input = Input(today: parts.clock.today, editingId: id, startingTemplate: template)

        self.state = state
        self.input = input
        self.output = Output(input: input, state: state)
        self.dependencies = parts
    }
}

public extension EntryModel {
    func showSelectedCategory() {
        let page = output.categoryPages.firstIndex { page in
            page.contains { $0.categoryId == state.category.id }
        }

        if state.presented.screen.categoryPage != page ?? 0 {
            state.presented.screen.categoryPage = page ?? 0
        }
    }

    func receive(
        _ wallet: Wallet,
        as role: WalletRole
    ) {
        state.presented.screen.addedWallet = AddedWallet(wallet: wallet, role: role)
    }

    func receive(_ deletion: Deletion) {
        state.notices.deletion.show(deletion)
    }

    func reloadAfterSheet() async {
        let added = state.presented.screen.addedWallet
        let needsWallets = state.presented.screen.reloadsWallets

        state.presented.screen.addedWallet = nil
        state.presented.screen.reloadsWallets = false
        await reloadAfterSheet(wallets: needsWallets, adding: added)
    }

    func show(_ next: EntryModel.Deck) {
        state.show(next)
    }

    func place(_ deck: EntryModel.Deck) {
        state.place(deck)
    }

    func resetDeck() {
        state.resetDeck()
    }

    func showCategoryPage(_ page: Int?) {
        state.showCategoryPage(page)
    }

    func closeSheet() {
        state.closeSheet()
    }

    func editMemo(_ isEditing: Bool) {
        state.editMemo(isEditing)
    }

    func openMenu(for category: EntryCategory) {
        state.openMenu(for: category)
    }

    func closeMenu() {
        state.closeMenu()
    }

    func toggleWalletEditing() {
        state.toggleWalletEditing()
    }

    func openBills(_ isOpen: Bool) {
        state.openBills(isOpen)
    }

    func showBills(_ isShown: Bool) {
        state.showBills(isShown)
    }

    func open(_ sheet: EntryModel.Sheet) {
        state.open(sheet)
    }

    func confirmDiscard() {
        state.confirmDiscard()
    }

    func setDate(_ date: LocalDate) {
        state.setDate(date)
    }

    func setDestination(_ id: Wallet.ID?) {
        state.setDestination(id)
    }

    func setCategory(_ id: EntryCategory.ID?) {
        state.setCategory(id)
    }

    func toggleTag(_ id: EntryTag.ID) {
        state.toggleTag(id)
    }

    func press(_ key: AmountCalculator.Key) {
        state.press(key)
    }

    func enter(_ target: EntryModel.KeypadTarget) {
        state.enter(target)
    }

    func setFee(_ amount: Int) {
        state.setFee(amount)
    }

    func start() async {
        let isFirst = !output.isLoaded

        state.notices.deletion.dismiss()
        state.notices.hiddenCategory.dismiss()

        if isFirst {
            await load()
        }

        state.outcome.send(.ready(isFirst: isFirst))
    }

    func load() async {
        do {
            let database = dependencies.database
            let limit = Self.recentMemoLimit
            let itemLimit = Self.recentItemNameLimit

            input.options = try await database.entryOptions()
            input.recentMemos = try await database.recentMemos(limit: limit)
            input.recentItemNames = try await database.recentItemNames(limit: itemLimit)
            input.readings = Self.readings(of: input.recentMemos + input.recentItemNames)
            input.allTemplates = try await database.templates()

            input.cardBills = try await database.recurrings()
                .filter { $0.type == .transfer && $0.closingDay != nil }

            input.weekStart = try await database.setting(.weekStart)
            input.monthStartDay = try await database.setting(.monthStartDay)
            input.carryoverFrom = try await database.setting(.budgetCarryoverFrom)
            input.receiptSavedCount = try await database.setting(.receiptSavedCount)
            input.receiptGuideHidden = try await database.setting(.receiptGuideHidden)
            input.budgets = try await database.budgets()
            try await loadEntry()
            try await loadHistory()

            if !output.isEditing {
                startNew()
            }

            if let startingTemplate = input.startingTemplate {
                apply(startingTemplate)
            }

            input.baseline = output.snapshot
        } catch {
            report(error)
        }
    }

    func select(_ type: Entry.Kind) {
        guard type != state.fields.type else {
            return
        }

        let isUntouched = !output.isEditing && !output.isChanged

        state.category.remember(for: state.fields.type)
        state.fields.type = type
        state.keypad.target = .amount
        state.place(Deck.start(for: type))

        if isUntouched,
           type != .transfer {
            setWallet(output.usualWalletId)
        }

        let remembered = state.category.byType[type]
        let categories = output.categories

        if categories.contains(where: { $0.id == remembered }) {
            state.setCategory(remembered)
        } else if !categories.contains(where: { $0.id == state.category.id }) {
            state.setCategory(categories.first?.id)
        }

        if type == .transfer {
            chooseDestination()
        }

        if isUntouched {
            input.baseline = output.snapshot
        }
    }

    func beginClosing() {
        state.closing.begin()
    }

    func newNoticeModel() -> EntryNoticeModel {
        EntryNoticeModel(parts: dependencies)
    }

    func newVoiceFlow() -> EntryVoiceFlow {
        EntryVoiceFlow(dependencies: .live(clock: dependencies.clock, wait: dependencies.wait))
    }

    func newReceiptFlow() -> EntryReceiptFlow {
        EntryReceiptFlow()
    }
}

extension EntryModel {
    static let recordAgainMessage = "同じ内容で新しい記録にしました"

    func report(_ error: any Error) {
        guard !(error is CancellationError) else {
            return
        }

        state.notices.error.show(Self.message(for: error))
    }
}

private extension EntryModel {
    func loadEntry() async throws {
        guard let editingId = input.editingId else {
            return
        }

        let database = dependencies.database

        guard var entry = try await database.entry(editingId) else {
            throw AppDatabase.EntryWriteError.entryNotFound
        }

        if let transferId = entry.transferId,
           let transfer = try await database.entry(transferId) {
            entry = transfer
            input.editingId = transferId
        }

        input.originalFee = try await database.fee(of: entry.id)
        input.original = entry
        state.fields.type = entry.type
        state.place(Deck.start(for: entry.type))
        state.keypad.setAmount(entry.amount)
        state.setDate(entry.date)
        state.setCategory(entry.categoryId)
        state.category.tagId = entry.tagId
        setWallet(entry.walletId)
        state.setDestination(entry.toWalletId)
        state.fields.memo = entry.memo ?? ""
        state.fields.filled.templateId = entry.templateId
        state.payment.billMonth = entry.billMonth
        state.keypad.setFee(input.originalFee?.amount ?? 0)
        state.items.list = try await database.entryItems(of: entry.id).map(EntryItem.Draft.init)
        state.items.taxIncluded = entry.taxIncluded
    }
}
