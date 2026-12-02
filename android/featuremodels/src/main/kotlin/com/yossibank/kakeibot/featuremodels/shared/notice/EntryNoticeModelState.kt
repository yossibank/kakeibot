package com.yossibank.kakeibot.featuremodels.shared.notice

import com.yossibank.kakeibot.featuremodels.shared.model.ScreenWait
import com.yossibank.kakeibot.featuremodels.shared.model.UndoNotice
import kotlin.time.Duration.Companion.seconds

class EntryNoticeModelState(
    wait: ScreenWait,
) {
    val notices = Notices(wait)

    class Notices(
        wait: ScreenWait,
    ) {
        internal val entry = UndoNotice<EntryNoticeModel.Notice>(wait)
    }

    val notice: EntryNoticeModel.Notice?
        get() = notices.entry.current

    val id: Int?
        get() = notices.entry.id

    internal fun show(notice: EntryNoticeModel.Notice) {
        notices.entry.show(
            item = notice,
            duration = notice.seconds.seconds,
        )
    }

    internal fun clear() {
        notices.entry.dismiss()
    }
}
