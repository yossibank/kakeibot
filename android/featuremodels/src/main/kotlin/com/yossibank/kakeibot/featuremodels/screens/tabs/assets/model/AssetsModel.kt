package com.yossibank.kakeibot.featuremodels.screens.tabs.assets.model

import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.icon.Icon
import com.yossibank.kakeibot.core.concepts.wallet.Wallet
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.featuremodels.shared.model.ErrorNotice
import com.yossibank.kakeibot.featuremodels.shared.model.ObservationRound
import com.yossibank.kakeibot.featuremodels.shared.model.ScreenParts
import com.yossibank.kakeibot.featuremodels.shared.model.TabScreenModel
import com.yossibank.kakeibot.store.queries.types.EntryList
import kotlinx.coroutines.flow.Flow

class AssetsModel(
    parts: ScreenParts,
    today: LocalDate,
    round: ObservationRound,
) : TabScreenModel {
    val state = AssetsModelState(parts.wait)
    val input = AssetsModelInput(today)
    val output = AssetsModelOutput(input)

    private val dependencies = Dependencies(parts.entryList, round)

    data class Row(
        val id: Identifier<Wallet>,
        val icon: Icon?,
        val name: String,
        val kind: Wallet.Kind,
        val balance: Long,
    )

    private class Dependencies(
        val entryList: Flow<EntryList>,
        val round: ObservationRound,
    )

    override val errorNotice: ErrorNotice
        get() = state.notices.error

    override val isLoadFailed: Boolean
        get() = input.list.isFailed

    override fun setToday(today: LocalDate) {
        input.today = today
    }

    override suspend fun observe() {
        dependencies.round.each {
            state.task.observe(
                values = dependencies.entryList,
                failure = loadFailedMessage,
                into = input::list,
            )
        }
    }

    override fun retry() {
        dependencies.round.restart()
    }

    companion object {
        const val loadFailedMessage = "残高を読めませんでした"
    }
}
