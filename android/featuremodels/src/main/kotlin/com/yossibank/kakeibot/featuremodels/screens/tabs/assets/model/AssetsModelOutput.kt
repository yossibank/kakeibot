package com.yossibank.kakeibot.featuremodels.screens.tabs.assets.model

import androidx.compose.runtime.derivedStateOf
import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.wallet.Holdings
import com.yossibank.kakeibot.core.concepts.wallet.Wallet
import com.yossibank.kakeibot.core.concepts.wallet.isDebt
import com.yossibank.kakeibot.core.concepts.wallet.role
import com.yossibank.kakeibot.featuremodels.shared.amount.AmountText
import com.yossibank.kakeibot.featuremodels.shared.amount.clamped

class AssetsModelOutput(
    private val input: AssetsModelInput,
) {
    val rows: List<AssetsModel.Row> by derivedStateOf {
        val list = input.list.value

        list?.wallets?.values.orEmpty()
            .filter { it.archivedAt == null }
            .sortedBy { it.sortOrder }
            .map { wallet ->
                AssetsModel.Row(
                    id = wallet.id,
                    icon = list?.icons?.get(wallet.iconId),
                    name = wallet.name,
                    kind = wallet.kind,
                    balance = list?.balance(
                        of = wallet,
                        through = input.today,
                    ) ?: 0L,
                )
            }
    }

    val assets: List<AssetsModel.Row>
        get() = rows.filter { !it.kind.isDebt }

    val debts: List<AssetsModel.Row>
        get() = rows.filter { it.kind.isDebt }

    val holdings: Holdings
        get() {
            fun total(role: Wallet.Kind.Role): Long =
                rows.filter { it.kind.role == role }.sumOf { it.balance }

            return Holdings(
                onHand = total(Wallet.Kind.Role.onHand),
                cards = total(Wallet.Kind.Role.card),
                investments = total(Wallet.Kind.Role.investment),
                loans = total(Wallet.Kind.Role.loan),
            )
        }

    val total: Long
        get() = holdings.available

    val netWorth: Long
        get() = holdings.netWorth

    val breakdownText: String
        get() {
            val holdings = holdings
            val onHand = "手持ち ${AmountText.text(holdings.onHand.clamped)}"
            val unpaid = AmountText.text(holdings.unpaid.clamped)
            val refund = AmountText.text(holdings.refund.clamped)

            return when {
                holdings.unpaid > 0 -> "$onHand・未払い $unpaid"
                holdings.refund > 0 -> "$onHand・返ってくる額 $refund"
                else -> onHand
            }
        }
}
