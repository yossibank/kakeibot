package com.yossibank.kakeibot.core.concepts.recurring

import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.recurring.CardBillFixture.date
import com.yossibank.kakeibot.core.concepts.recurring.CardBillFixture.plan
import com.yossibank.kakeibot.core.concepts.recurring.CardBillFixture.recurring
import com.yossibank.kakeibot.core.concepts.recurring.CardBillFixture.wallet
import com.yossibank.kakeibot.core.concepts.wallet.Wallet
import org.junit.Test
import java.time.Instant
import kotlin.test.assertEquals

class CardBillPlanTest {
    private val now = Instant.ofEpochSecond(1_791_000_000)
    private val today = date("2026-10-20")

    @Test
    fun subtractsPlannedCostsOfSourceThroughBillDate() {
        val bank = wallet(Wallet.Kind.bank, balance = 500_000, at = now)
        val saving = wallet(Wallet.Kind.bank, balance = 0, at = now)
        val card = wallet(Wallet.Kind.card, balance = 0, at = now)

        val recurrings = listOf(
            recurring(from = bank.id, to = card.id, amount = 200_000, day = 28),
            plan(Entry.Kind.expense, wallet = bank.id, amount = 130_000, day = 28),
            plan(
                Entry.Kind.transfer,
                wallet = bank.id,
                amount = 20000,
                day = 25,
                to = saving.id,
                fee = 110,
            ),
            plan(Entry.Kind.expense, wallet = bank.id, amount = 5000, day = 29),
            plan(Entry.Kind.expense, wallet = saving.id, amount = 7000, day = 22),
        )

        val upcoming = CardBill.upcoming(
            recurrings = recurrings,
            wallets = listOf(bank, saving, card),
            entries = emptyList(),
            valuations = emptyList(),
            adjustments = emptyList(),
            after = today,
        )

        assertEquals(listOf(349_890L), upcoming.map { it.balanceBefore })
        assertEquals(listOf(149_890L), upcoming.map { it.balanceAfter })
    }

    @Test
    fun addsPlannedIncomeOnlyBeforeBillDate() {
        val bank = wallet(Wallet.Kind.bank, balance = 100_000, at = now)
        val saving = wallet(Wallet.Kind.bank, balance = 90000, at = now)
        val card = wallet(Wallet.Kind.card, balance = 0, at = now)

        val recurrings = listOf(
            recurring(from = bank.id, to = card.id, amount = 30000, day = 27),
            plan(Entry.Kind.income, wallet = bank.id, amount = 280_000, day = 23),
            plan(Entry.Kind.transfer, wallet = saving.id, amount = 40000, day = 26, to = bank.id),
            plan(Entry.Kind.income, wallet = bank.id, amount = 50000, day = 27),
        )

        val upcoming = CardBill.upcoming(
            recurrings = recurrings,
            wallets = listOf(bank, saving, card),
            entries = emptyList(),
            valuations = emptyList(),
            adjustments = emptyList(),
            after = today,
        )

        assertEquals(listOf(420_000L), upcoming.map { it.balanceBefore })
    }

    @Test
    fun countsRecordedPlanOnlyOnce() {
        val bank = wallet(Wallet.Kind.bank, balance = 100_000, at = now)
        val card = wallet(Wallet.Kind.card, balance = 0, at = now)
        val rent = plan(Entry.Kind.expense, wallet = bank.id, amount = 30000, day = 21)

        val entry = Entry(
            type = Entry.Kind.expense,
            amount = 30000,
            date = date("2026-10-21"),
            categoryId = null,
            walletId = bank.id,
            recurringId = rent.id,
            recurringDate = date("2026-10-21"),
            createdAt = now,
            updatedAt = now,
        )

        val upcoming = CardBill.upcoming(
            recurrings = listOf(
                recurring(from = bank.id, to = card.id, amount = 30000, day = 27),
                rent,
            ),
            wallets = listOf(bank, card),
            entries = listOf(entry),
            valuations = emptyList(),
            adjustments = emptyList(),
            after = today,
        )

        assertEquals(listOf(70000L), upcoming.map { it.balanceBefore })
    }
}
