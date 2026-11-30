import Core
import Foundation
import Observation
import Store

@MainActor
@Observable
public final class RecurringEditModel: ScreenPerforming {
    public let state: State
    public let input: Input
    public let output: Output
    public let flow: EditFlow<Void>

    let dependencies: ScreenParts

    public init(
        parts: ScreenParts,
        today: LocalDate,
        type: Entry.Kind = .expense,
        editing id: Recurring.ID? = nil,
        paying wallet: Wallet.ID? = nil
    ) {
        let state = State(
            type: type,
            today: today,
            isScheduleOpen: id == nil,
            wait: parts.wait
        )

        let input = Input(today: today, editingId: id, paidWallet: wallet)

        let output = Output(input: input, state: state)
        let source = Source(state: state, input: input, output: output, parts: parts)

        self.state = state
        self.input = input
        self.output = output
        self.flow = EditFlow(source: source)
        self.dependencies = parts
    }
}

public extension RecurringEditModel {
    static let remindChoices: [Int?] = [nil, 0, 1, 3, 7]
    static let destinationTitle = "振替先"

    func load() async {
        do {
            input.options = try await dependencies.database.entryOptions()
            input.cardBills = try await dependencies.database.recurrings()
            try await loadLoanBalances()
            try await loadRecurring()
            presetPayment()

            if state.fields.categoryId == nil {
                state.fields.categoryId = output.categories.first?.id
            }

            suggestHolidayShift()

            if state.fields.walletId == nil {
                setWallet(output.wallets.first?.id)
            }

            presetDestination()
            chooseCountMode()
            input.baseline = output.draft
        } catch is CancellationError {
            return
        } catch {
            state.notices.error.show(Self.loadFailedMessage)
        }
    }

    func select(_ type: Entry.Kind) {
        guard type != state.fields.type else {
            return
        }

        state.fields.type = type
        state.fields.categoryId = output.categories.first?.id
        presetDestination()
        suggestHolidayShift()
    }

    func select(category id: EntryCategory.ID) {
        state.fields.categoryId = id
        suggestHolidayShift()
    }

    func refreshAuthorization(_ permission: NotificationPermission) async {
        input.permission = permission
        input.authorization = await permission.authorization()
    }

    @discardableResult
    func save() async -> Void? {
        await save(permission: input.permission)
    }

    @discardableResult
    func save(permission: NotificationPermission) async -> Void? {
        await source.save(permission: permission)
    }

    func setWallet(_ id: Wallet.ID?) {
        guard id != state.fields.walletId else {
            return
        }

        state.fields.walletId = id
        state.fields.billShift = 0
    }

    func selectDestination(_ id: Wallet.ID) {
        state.fields.toWalletId = id
    }

    func press(_ key: AmountCalculator.Key) {
        state.submodels.amount.press(key)
    }

    func pressFee(_ key: AmountCalculator.Key) {
        state.submodels.fee.press(key)
    }

    func setFee(_ amount: Int) {
        state.submodels.fee = AmountCalculator(amount: amount)
    }

    func choose(_ shift: HolidayShift) {
        state.fields.schedule.choose(shift)
    }

    func toggleSchedule() {
        state.fields.schedule.isOpen.toggle()
    }
}

extension RecurringEditModel {
    static let billClosingDay = 31
    static let billPaymentDay = 27
    static let loadFailedMessage = "固定費を読めませんでした"

    var source: Source {
        Source(state: state, input: input, output: output, parts: dependencies)
    }

    func presetPayment() {
        guard
            !output.isEditing,
            let target = input.paidWallet
        else {
            return
        }

        let wallets = output.wallets
        let bank = wallets.first { $0.kind == .bank && $0.id != target }
        let other = wallets.first { $0.id != target }

        state.fields.type = .transfer
        state.fields.categoryId = nil
        state.fields.toWalletId = target
        setWallet((bank ?? other)?.id)
        state.fields.schedule.day = Self.billPaymentDay

        let destination = output.selectedDestination
        let name = destination?.name ?? ""

        if destination?.kind == .card {
            state.fields.schedule.closingDay = Self.billClosingDay
            state.fields.memo = name
        } else {
            state.fields.memo = "\(name)の返済"
        }
    }

    func presetDestination() {
        guard
            state.fields.type == .transfer,
            state.fields.toWalletId == nil
        else {
            return
        }

        state.fields.toWalletId = output.wallets.first { $0.id != state.fields.walletId }?.id
    }

    func suggestHolidayShift() {
        guard !output.isEditing else {
            return
        }

        state.fields.schedule.suggest(output.suggestedHolidayShift)
    }

    func loadRecurring() async throws {
        guard let editingId = input.editingId else {
            return
        }

        let recurrings = try await dependencies.database.recurrings(includingHidden: true)
        let recurring = recurrings.first { $0.id == editingId }

        guard let recurring else {
            throw AppDatabase.RecurringWriteError.recurringNotFound
        }

        input.isHidden = recurring.archivedAt != nil
        input.generatedUntil = recurring.generatedUntil
        apply(RecurringDraft(recurring))
        state.repayment.load(final: recurring.finalAmount)
    }

    func apply(_ draft: RecurringDraft) {
        state.fields.type = draft.type
        state.submodels.amount = AmountCalculator(amount: draft.amount)
        state.fields.categoryId = draft.categoryId
        state.fields.walletId = draft.walletId
        state.fields.toWalletId = draft.toWalletId
        state.fields.memo = draft.memo
        state.fields.schedule.frequency = draft.frequency
        state.fields.schedule.month = draft.month
        state.fields.schedule.day = draft.day
        state.fields.schedule.load(draft.holidayShift)
        state.fields.schedule.closingDay = draft.closingDay
        state.submodels.fee = AmountCalculator(amount: draft.fee)
        state.fields.billShift = draft.billShift
        state.fields.schedule.startDate = draft.startDate
        state.fields.schedule.endDate = draft.endDate
        state.fields.schedule.remindDaysBefore = draft.remindDaysBefore
    }
}
