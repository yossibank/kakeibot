package com.yossibank.kakeibot.store.records.rows

import androidx.room.ColumnInfo
import androidx.room.Dao
import androidx.room.Entity
import androidx.room.ForeignKey
import androidx.room.Index
import androidx.room.PrimaryKey
import androidx.room.Query
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.reward.RewardLog
import com.yossibank.kakeibot.core.concepts.reward.RewardRule
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.store.records.interfaces.InsertableDao
import com.yossibank.kakeibot.store.records.interfaces.TableBinding
import com.yossibank.kakeibot.store.records.interfaces.decoded
import com.yossibank.kakeibot.store.records.interfaces.storedInstant
import com.yossibank.kakeibot.store.records.interfaces.storedValue
import com.yossibank.kakeibot.store.records.values.databaseValue
import com.yossibank.kakeibot.store.records.values.fromDatabaseValue

@Entity(
    tableName = "reward_log",
    foreignKeys = [
        ForeignKey(
            entity = RewardRuleRecord::class,
            parentColumns = ["id"],
            childColumns = ["rule_id"],
        ),
    ],
    indices = [
        Index(
            value = ["rule_id", "date"],
            unique = true,
        ),
    ],
)
data class RewardLogRecord(
    @PrimaryKey val id: String,
    @ColumnInfo(name = "rule_id") val ruleId: String,
    val date: String,
    val amount: Int,
    @ColumnInfo(name = "created_at") val createdAt: String,
)

data class RewardLogTotal(
    @ColumnInfo(name = "rule_id") val ruleId: String,
    val count: Int,
    val amount: Long,
)

@Dao
interface RewardLogRecordDao : InsertableDao<RewardLogRecord> {
    @Query("SELECT * FROM reward_log ORDER BY id")
    suspend fun all(): List<RewardLogRecord>

    @Query("DELETE FROM reward_log")
    suspend fun deleteAll()

    @Query("SELECT * FROM reward_log ORDER BY date DESC, created_at DESC")
    suspend fun latestFirst(): List<RewardLogRecord>

    @Query(
        """
        SELECT rule_id, COUNT(*) AS count, SUM(amount) AS amount
        FROM reward_log
        GROUP BY rule_id
        """,
    )
    suspend fun totals(): List<RewardLogTotal>

    @Query("SELECT * FROM reward_log WHERE rule_id = :ruleId AND date = :date")
    suspend fun on(
        ruleId: String,
        date: String,
    ): List<RewardLogRecord>

    @Query("DELETE FROM reward_log WHERE rule_id = :ruleId AND date = :date")
    suspend fun deleteOn(
        ruleId: String,
        date: String,
    )

    @Query("SELECT COUNT(*) FROM reward_log WHERE rule_id = :ruleId")
    suspend fun countOfRule(ruleId: String): Int

    @Query("SELECT COUNT(*) FROM reward_log")
    suspend fun count(): Int
}

fun RewardLog.record(): RewardLogRecord = RewardLogRecord(
    id = id.databaseValue,
    ruleId = ruleId.databaseValue,
    date = date.databaseValue,
    amount = amount,
    createdAt = createdAt.storedValue,
)

fun RewardLogRecord.rewardLog(): RewardLog? {
    val id = Identifier.fromDatabaseValue<RewardLog>(id) ?: return null
    val ruleId = Identifier.fromDatabaseValue<RewardRule>(ruleId) ?: return null
    val date = LocalDate.fromDatabaseValue(date) ?: return null
    val createdAt = storedInstant(createdAt) ?: return null

    return RewardLog(
        id = id,
        ruleId = ruleId,
        date = date,
        amount = amount,
        createdAt = createdAt,
    )
}

internal val rewardLogTable = TableBinding<RewardLog>(
    all = { rewardLogDao().all().map { it.decoded(RewardLogRecord::rewardLog) } },
    insert = { rewardLogDao().insert(it.record()) },
    deleteAll = { rewardLogDao().deleteAll() },
)
