import Core
import Foundation
import Observation
import Store

@MainActor
@Observable
public final class BudgetListModel {
    public let state: State
    public let input: Input
    public let output: Output

    let dependencies: Dependencies

    public init(
        parts: ScreenParts,
        today: LocalDate
    ) {
        let state = State(wait: parts.wait)
        let input = Input(today: today)

        self.state = state
        self.input = input
        self.output = Output(input: input, state: state)
        self.dependencies = Dependencies(database: parts.database)
    }
}

extension BudgetListModel {
    struct Dependencies {
        let database: AppDatabase
    }
}

public extension BudgetListModel {
    func load() async {
        let database = dependencies.database

        do {
            input.monthStartDay = try await database.setting(.monthStartDay)
            input.month = input.today.periodMonth(startingOn: input.monthStartDay)
            input.budgets = try await database.budgets()
            input.categoryList = try await database.categoryList()
            input.entryList = try await database.entryList()
            input.recurrings = try await database.recurrings()
            input.carryoverFrom = try await database.setting(.budgetCarryoverFrom)
        } catch {
            state.notices.error.show(Self.loadFailedMessage)
        }
    }

    func setCarryover(_ isOn: Bool) async {
        let start = isOn ? input.month : nil
        await saveCarryoverFrom(start)
    }

    @discardableResult
    func resetCarryover() async -> YearMonth? {
        guard
            let previous = input.carryoverFrom,
            output.carryover != 0,
            await saveCarryoverFrom(input.month) else {
            state.notices.resetFrom.dismiss()
            return nil
        }

        state.notices.resetFrom.show(previous)

        return previous
    }

    func restoreCarryover(from start: YearMonth) async {
        await saveCarryoverFrom(start, failure: Self.restoreFailedMessage)
    }

    func startEditing(_ target: Target) {
        let amount = output.amount(for: target.categoryId) ?? 0
        state.submodels.calculator = AmountCalculator(amount: amount)
        state.presented.editing = target
    }

    func closeEditing() {
        if output.isChanged {
            state.presented.prompt.show(.discard)
        } else {
            cancelEditing()
        }
    }

    func cancelEditing() {
        state.presented.editing = nil

        if state.presented.prompt.isShowing(.discard) {
            state.presented.prompt.close(.discard)
        }
    }

    func save() async {
        guard output.canSave else {
            return
        }

        await setBudget(state.submodels.calculator.amount)
    }

    func finishEditing() async {
        guard
            output.canSave,
            state.submodels.calculator.amount != output.editingAmount
        else {
            cancelEditing()
            return
        }

        await setBudget(state.submodels.calculator.amount)
    }

    @discardableResult
    func clear() async -> Cleared? {
        guard
            let editing = state.presented.editing,
            let amount = output.editingAmount,
            await setBudget(nil) else {
            return nil
        }

        let cleared = Cleared(
            target: editing,
            amount: amount,
            month: input.month
        )

        state.notices.cleared.show(cleared)

        return cleared
    }

    func restore(_ cleared: Cleared) async {
        do {
            try await dependencies.database.setBudget(
                cleared.amount,
                for: cleared.target.categoryId,
                from: cleared.month
            )

            input.budgets = try await dependencies.database.budgets()
        } catch {
            state.notices.error.show(Self.restoreFailedMessage, for: error)
        }
    }

    func choose(_ suggestion: BudgetListModel.Suggestion) {
        state.submodels.calculator = AmountCalculator(amount: suggestion.amount)
    }

    func press(_ key: AmountCalculator.Key) {
        state.submodels.calculator.press(key)
    }
}

private extension BudgetListModel {
    static let loadFailedMessage = "予算を読めませんでした"
    static let saveFailedMessage = "予算を保存できませんでした"
    static let restoreFailedMessage = "元に戻せませんでした"

    @discardableResult
    func setBudget(_ amount: Int?) async -> Bool {
        guard let editing = state.presented.editing else {
            return false
        }

        do {
            try await dependencies.database.setBudget(
                amount,
                for: editing.categoryId,
                from: input.month
            )

            input.budgets = try await dependencies.database.budgets()
            state.presented.editing = nil

            return true
        } catch {
            state.notices.error.show(Self.saveFailedMessage, for: error)
            return false
        }
    }

    @discardableResult
    func saveCarryoverFrom(
        _ start: YearMonth?,
        failure: String = BudgetListModel.saveFailedMessage
    ) async -> Bool {
        do {
            try await dependencies.database.setSetting(.budgetCarryoverFrom, to: start)
            input.carryoverFrom = start
            return true
        } catch {
            state.notices.error.show(failure, for: error)
            return false
        }
    }
}

extension BudgetListModel: SettingsFoldModel {
    public func foldStore() -> SettingsFoldStore {
        SettingsFoldStore(dependencies.database)
    }
}
