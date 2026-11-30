package com.yossibank.kakeibot.featuremodels.screens.main

import org.junit.Test
import kotlin.test.assertEquals

class TabSelectionTest {
    @Test
    fun startsOnHome() {
        val tabs = MainModel.TabSelection()

        assertEquals(MainModel.Tab.home, tabs.current)
        assertEquals(setOf(MainModel.Tab.home), tabs.visited)
    }

    @Test
    fun remembersVisitedTabs() {
        val tabs = MainModel.TabSelection()
            .selected(MainModel.Tab.review)
            .selected(MainModel.Tab.home)

        assertEquals(MainModel.Tab.home, tabs.current)
        assertEquals(setOf(MainModel.Tab.home, MainModel.Tab.review), tabs.visited)
    }
}
