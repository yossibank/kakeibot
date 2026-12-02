package com.yossibank.kakeibot.store.records.interfaces

interface SortableTable<Value : Any> {
    val name: String

    fun notFound(): Throwable
}
