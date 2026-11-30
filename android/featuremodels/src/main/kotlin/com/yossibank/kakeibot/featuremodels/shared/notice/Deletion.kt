package com.yossibank.kakeibot.featuremodels.shared.notice

import com.yossibank.kakeibot.store.writes.types.Deletion as StoreDeletion

class Deletion internal constructor(
    internal val store: StoreDeletion,
) {
    override fun equals(other: Any?): Boolean = other is Deletion && other.store == store

    override fun hashCode(): Int = store.hashCode()

    companion object {
        fun merging(deletions: List<Deletion>): Deletion = Deletion(
            store = StoreDeletion.merging(deletions.map { it.store }),
        )
    }
}
