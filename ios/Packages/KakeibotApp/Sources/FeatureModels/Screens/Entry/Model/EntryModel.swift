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
        let input = Input(today: parts.clock.today, editingId: id, startingTemplate: template)

        let state = State(
            type: type,
            date: date,
            input: input,
            parts: parts
        )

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

            input.options = try await database.entryOptions()
            input.recentMemos = try await database.recentMemos(limit: limit)
            input.readings = Self.readings(of: input.recentMemos)
            input.allTemplates = try await database.templates()

            input.cardBills = try await database.recurrings()
                .filter { $0.type == .transfer && $0.closingDay != nil }

            input.weekStart = try await database.setting(.weekStart)
            input.monthStartDay = try await database.setting(.monthStartDay)
            input.carryoverFrom = try await database.setting(.budgetCarryoverFrom)
            input.budgets = try await database.budgets()
            try await state.submodels.items.load()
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
        place(Deck.start(for: type))

        if isUntouched,
           type != .transfer {
            setWallet(output.usualWalletId)
        }

        let remembered = state.category.byType[type]
        let categories = output.categories

        if categories.contains(where: { $0.id == remembered }) {
            setCategory(remembered)
        } else if !categories.contains(where: { $0.id == state.category.id }) {
            setCategory(categories.first?.id)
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

    func setDate(_ date: LocalDate) {
        state.submodels.payment.setDate(date)
    }

    func setDestination(_ id: Wallet.ID?) {
        state.submodels.payment.setDestination(id)
    }

    func setCategory(_ id: EntryCategory.ID?) {
        state.category.select(id)
    }

    func toggleTag(_ id: EntryTag.ID) {
        state.category.toggleTag(id)
    }

    func press(_ key: AmountCalculator.Key) {
        state.keypad.press(key)
    }

    func enter(_ target: EntryModel.KeypadTarget) {
        state.keypad.target = switch (target, state.fields.type) {
        case (.fee, .transfer), (.refund, .expense): target
        default: .amount
        }
    }

    func setFee(_ amount: Int) {
        state.keypad.setFee(amount)
    }

    func clearRefund() {
        state.keypad.setRefund(0)
        show(.amount)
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

    func clearForNext() {
        state.keypad = EntryModel.Keypad()
        state.fields.memo = ""
        state.submodels.items.clear()
        state.category.tagId = nil
        state.submodels.payment.setBillMonth(nil)
        state.fields.filled = EntryModel.Filled()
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
        place(Deck.start(for: entry.type))
        state.keypad.setAmount(entry.amount)
        state.keypad.setRefund(entry.refundAmount)
        setDate(entry.date)
        setCategory(entry.categoryId)
        state.category.tagId = entry.tagId
        setWallet(entry.walletId)
        setDestination(entry.toWalletId)
        state.fields.memo = entry.memo ?? ""
        state.fields.filled.templateId = entry.templateId
        state.submodels.payment.setBillMonth(entry.billMonth)
        state.keypad.setFee(input.originalFee?.amount ?? 0)
        try await state.submodels.items.load(entry)
    }
}
