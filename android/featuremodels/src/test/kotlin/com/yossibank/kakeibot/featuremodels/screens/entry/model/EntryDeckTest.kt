package com.yossibank.kakeibot.featuremodels.screens.entry.model

import com.yossibank.kakeibot.core.concepts.entry.Entry
import org.junit.Test
import kotlin.test.assertEquals

class EntryDeckTest {
    @Test
    fun pointsWalletsToTheTransferField() {
        val source = EntryModel.Field.wallet
        val destination = EntryModel.Field.toWallet

        assertEquals(EntryModel.Field.wallet, source.field(of = Entry.Kind.expense))
        assertEquals(EntryModel.Field.transfer, source.field(of = Entry.Kind.transfer))
        assertEquals(EntryModel.Field.transfer, destination.field(of = Entry.Kind.transfer))
        assertEquals(EntryModel.Field.fee, EntryModel.Field.fee.field(of = Entry.Kind.transfer))
    }

    @Test
    fun ordersFieldsByTheirPlaces() {
        assertEquals(0, EntryModel.Field.category.order(of = Entry.Kind.expense))
        assertEquals(1, EntryModel.Field.wallet.order(of = Entry.Kind.expense))
        assertEquals(2, EntryModel.Field.date.order(of = Entry.Kind.expense))
        assertEquals(3, EntryModel.Field.amount.order(of = Entry.Kind.expense))
        assertEquals(0, EntryModel.Field.toWallet.order(of = Entry.Kind.transfer))
        assertEquals(1, EntryModel.Field.fee.order(of = Entry.Kind.transfer))
    }
}
