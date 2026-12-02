package com.yossibank.kakeibot.featuremodels.screens.settings.budgets

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.budget.amount
import com.yossibank.kakeibot.core.concepts.date.YearMonth
import com.yossibank.kakeibot.core.concepts.entry.AmountCalculator
import com.yossibank.kakeibot.featuremodels.shared.model.ErrorNotice
import com.yossibank.kakeibot.featuremodels.shared.model.ModelTask
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenEditable
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenWait
import com.yossibank.kakeibot.featuremodels.shared.model.UndoNotice

class BudgetListModelState(
    wait: ScreenWait,
) {
    val notices = Notices(wait)
    val task = ModelTask(notices.error)
    val submodels = Submodels()
    val presented = Presented()

    class Presented : ScreenEditable {
        var editing: BudgetListModel.Target? by mutableStateOf(null)
            internal set
    }

    class Notices(
        wait: ScreenWait,
    ) {
        val error = ErrorNotice(wait)
        val cleared = UndoNotice<BudgetListModel.Cleared>(wait)
        val resetFrom = UndoNotice<YearMonth>(wait)
    }

    class Submodels {
        var calculator by mutableStateOf(AmountCalculator())
            internal set
    }

    fun startEditing(
        target: BudgetListModel.Target,
        amount: Int,
    ) {
        submodels.calculator = AmountCalculator(amount = amount)
        presented.editing = target
    }

    fun cancelEditing() {
        presented.editing = null
    }

    fun choose(suggestion: BudgetListModel.Suggestion) {
        submodels.calculator = AmountCalculator(amount = suggestion.amount)
    }

    fun press(key: AmountCalculator.Key) {
        submodels.calculator = submodels.calculator.press(key)
    }
}
