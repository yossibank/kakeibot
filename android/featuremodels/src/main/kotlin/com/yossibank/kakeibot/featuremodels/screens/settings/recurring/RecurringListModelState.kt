package com.yossibank.kakeibot.featuremodels.screens.settings.recurring

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.recurring.Recurring
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.featuremodels.shared.model.ErrorNotice
import com.yossibank.kakeibot.featuremodels.shared.model.ModelTask
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenEditable
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenWait
import com.yossibank.kakeibot.featuremodels.shared.model.Shown
import com.yossibank.kakeibot.featuremodels.shared.model.UndoNotice
import com.yossibank.kakeibot.featuremodels.shared.notice.Deletion

class RecurringListModelState(
    editing: RecurringListModel.Editing?,
    wait: ScreenWait,
) {
    val notices = Notices(wait)
    val task = ModelTask(notices.error)
    val presented = Presented(editing)

    var fields: Fields by mutableStateOf(Fields())
        private set

    var type: Entry.Kind by mutableStateOf(Entry.Kind.expense)
        private set

    data class Fields(
        val movingOrder: List<Identifier<Recurring>>? = null,
    ) : ScreenEditable

    class Presented(
        editing: RecurringListModel.Editing?,
    ) : ScreenEditable {
        val editing = Shown(editing)
        val deleting = Shown<RecurringListModel.DeleteTarget>()
        val row = Shown<Identifier<Recurring>>()
    }

    class Notices(
        wait: ScreenWait,
    ) {
        val error = ErrorNotice(wait)
        val hidden = UndoNotice<Identifier<Recurring>>(wait)
        val deleted = UndoNotice<Deletion>(wait)
    }

    fun move(
        id: Identifier<Recurring>,
        to: Int,
        among: List<Identifier<Recurring>>,
    ) {
        val order = (fields.movingOrder ?: among).toMutableList()
        val from = order.indexOf(id)

        if (from < 0) {
            return
        }

        val target = to.coerceIn(0, order.lastIndex)

        if (from == target) {
            return
        }

        order.removeAt(from)
        order.add(target, id)
        fields = fields.copy(movingOrder = order)
    }

    fun cancelMoving() {
        fields = fields.copy(movingOrder = null)
    }

    fun open(id: Identifier<Recurring>?) {
        if (id == null) {
            presented.row.closeAll()
        } else {
            presented.row.show(id)
        }
    }

    fun select(type: Entry.Kind) {
        presented.row.closeAll()
        this.type = type
    }
}
