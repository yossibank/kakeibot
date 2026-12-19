package com.yossibank.kakeibot.featuremodels.screens.entry.sheet

import com.yossibank.kakeibot.featuremodels.screens.entry.model.addItem
import com.yossibank.kakeibot.featuremodels.screens.entry.model.item
import com.yossibank.kakeibot.featuremodels.screens.entry.model.loadedModel
import com.yossibank.kakeibot.featuremodels.screens.entry.model.newItemModel
import com.yossibank.kakeibot.featuremodels.screens.entry.model.showsSwipeHint
import com.yossibank.kakeibot.featuremodels.support.ModelWait
import com.yossibank.kakeibot.featuremodels.support.modelTest
import com.yossibank.kakeibot.store.queries.methods.setting
import com.yossibank.kakeibot.store.records.settingkeys.SettingKey
import com.yossibank.kakeibot.store.records.settingkeys.itemSwipeShown
import kotlinx.coroutines.launch
import org.junit.Test
import kotlin.test.assertFalse
import kotlin.test.assertNull
import kotlin.test.assertTrue

class EntryItemModelSwipeHintTest {
    @Test
    fun showsSwipeHintOnlyOnce() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        entry.addItem(item("牛乳", amount = 200))
        val items = entry.newItemModel()

        val hint = launch { items.showSwipeHint(entry) }
        ModelWait.until { setup.wait.isSleeping }
        setup.wait.advance(by = EntryItemModel.swipeHintDelay)
        hint.join()
        val peeking = items.output.isPeeking(0)
        setup.wait.advance(by = EntryItemModel.swipeHintDuration)
        val saved = setup.database.setting(SettingKey.itemSwipeShown)
        val next = setup.loadedModel()
        next.addItem(item("牛乳", amount = 200))

        assertTrue(peeking)
        assertFalse(items.output.isPeeking(0))
        assertTrue(saved)
        assertFalse(next.output.showsSwipeHint)
    }

    @Test
    fun skipsSwipeHintWhenSlipOpensWhileWaiting() = modelTest(today = "2026-10-12") { setup ->
        val entry = setup.loadedModel()
        entry.addItem(item("牛乳", amount = 200))
        val items = entry.newItemModel()

        val hint = launch { items.showSwipeHint(entry) }
        ModelWait.until { setup.wait.isSleeping }
        items.startAdding(entry)
        setup.wait.advance(by = EntryItemModel.swipeHintDelay)
        hint.join()
        val saved = setup.database.setting(SettingKey.itemSwipeShown)

        assertNull(items.state.notices.swipeHint.current)
        assertFalse(saved)
    }
}
