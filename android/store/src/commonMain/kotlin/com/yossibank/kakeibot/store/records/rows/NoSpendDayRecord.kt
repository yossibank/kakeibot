package com.yossibank.kakeibot.store.records.rows

import androidx.room.ColumnInfo
import androidx.room.Dao
import androidx.room.Entity
import androidx.room.PrimaryKey
import androidx.room.Query
import androidx.room.Upsert
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.entry.NoSpendDay
import com.yossibank.kakeibot.store.records.interfaces.InsertableDao
import com.yossibank.kakeibot.store.records.interfaces.TableBinding
import com.yossibank.kakeibot.store.records.interfaces.decoded
import com.yossibank.kakeibot.store.records.interfaces.storedInstant
import com.yossibank.kakeibot.store.records.interfaces.storedValue
import com.yossibank.kakeibot.store.records.values.databaseValue
import com.yossibank.kakeibot.store.records.values.fromDatabaseValue

@Entity(tableName = "no_spend_day")
data class NoSpendDayRecord(
    @PrimaryKey val date: String,
    @ColumnInfo(name = "created_at") val createdAt: String,
)

@Dao
interface NoSpendDayRecordDao : InsertableDao<NoSpendDayRecord> {
    @Query("SELECT * FROM no_spend_day ORDER BY date")
    suspend fun all(): List<NoSpendDayRecord>

    @Query("DELETE FROM no_spend_day")
    suspend fun deleteAll()

    @Query("SELECT * FROM no_spend_day WHERE date >= :start")
    suspend fun since(start: String): List<NoSpendDayRecord>

    @Upsert
    suspend fun save(record: NoSpendDayRecord)

    @Query("SELECT * FROM no_spend_day WHERE date = :date")
    suspend fun find(date: String): NoSpendDayRecord?

    @Query("DELETE FROM no_spend_day WHERE date = :date")
    suspend fun delete(date: String)

    @Query("SELECT COUNT(*) FROM no_spend_day")
    suspend fun count(): Int
}

fun NoSpendDay.record(): NoSpendDayRecord = NoSpendDayRecord(
    date = date.databaseValue,
    createdAt = createdAt.storedValue,
)

fun NoSpendDayRecord.noSpendDay(): NoSpendDay? {
    val date = LocalDate.fromDatabaseValue(date) ?: return null
    val createdAt = storedInstant(createdAt) ?: return null

    return NoSpendDay(
        date = date,
        createdAt = createdAt,
    )
}

internal val noSpendDayTable = TableBinding<NoSpendDay>(
    all = { noSpendDayDao().all().map { it.decoded(NoSpendDayRecord::noSpendDay) } },
    insert = { noSpendDayDao().insert(it.record()) },
    deleteAll = { noSpendDayDao().deleteAll() },
)
