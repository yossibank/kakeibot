package com.yossibank.kakeibot.featuremodels.screens.settings.recurring

import androidx.compose.runtime.getValue
import androidx.compose.runtime.setValue
import com.yossibank.kakeibot.core.concepts.category.EntryCategory
import com.yossibank.kakeibot.core.concepts.date.HolidayShift
import com.yossibank.kakeibot.core.concepts.date.LocalDate
import com.yossibank.kakeibot.core.concepts.entry.Entry
import com.yossibank.kakeibot.core.concepts.icon.Icon
import com.yossibank.kakeibot.core.concepts.notification.NotificationAuthorization
import com.yossibank.kakeibot.core.concepts.recurring.Recurring
import com.yossibank.kakeibot.core.concepts.recurring.RecurringDraft
import com.yossibank.kakeibot.core.concepts.recurring.billChoiceCount
import com.yossibank.kakeibot.core.concepts.recurring.billDates
import com.yossibank.kakeibot.core.concepts.recurring.cardBill
import com.yossibank.kakeibot.core.concepts.recurring.nextDate
import com.yossibank.kakeibot.core.concepts.wallet.Wallet
import com.yossibank.kakeibot.core.shared.Identifier
import com.yossibank.kakeibot.featuremodels.shared.entrylist.EntryText
import com.yossibank.kakeibot.featuremodels.shared.model.ModelTask
import java.time.Instant

class RecurringEditModelOutput(
    internal val input: RecurringEditModelInput,
    internal val state: RecurringEditModelState,
) {
    val amount: Int
        get() = state.submodels.calculator.amount

    val fee: Int
        get() = state.submodels.feeCalculator.amount

    fun icon(of: Identifier<Icon>): Icon? = input.options?.icons?.get(of)

    val walletTitle: String
        get() = EntryText.walletTitle(state.fields.form.type)

    val billRecurring: Recurring?
        get() {
            if (state.fields.form.type == Entry.Kind.transfer) {
                return null
            }

            return input.cardBills.cardBill(paidBy = state.fields.form.walletId)
        }

    val billDates: List<LocalDate>
        get() {
            val bill = billRecurring ?: return emptyList()
            val next = previewRow.next ?: return emptyList()

            return bill.billDates(
                used = next,
                count = Recurring.billChoiceCount,
            )
        }

    val canUseClosingDay: Boolean
        get() = state.fields.form.type == Entry.Kind.transfer &&
            selectedDestination?.kind == Wallet.Kind.card

    val isCardBill: Boolean
        get() = canUseClosingDay && state.fields.form.closingDay != null

    val isLoanRepayment: Boolean
        get() = state.fields.form.type == Entry.Kind.transfer &&
            selectedDestination?.kind == Wallet.Kind.loan

    val isNotificationDenied: Boolean
        get() {
            val isDenied = input.authorization == NotificationAuthorization.denied
            return state.fields.form.remindDaysBefore != null && isDenied
        }

    val categories: List<EntryCategory>
        get() = when (state.fields.form.type) {
            Entry.Kind.expense -> input.options?.expenseCategories.orEmpty()
            Entry.Kind.income -> input.options?.incomeCategories.orEmpty()
            Entry.Kind.transfer -> emptyList()
        }

    val wallets: List<Wallet>
        get() = input.options?.wallets.orEmpty()

    val selectedCategory: EntryCategory?
        get() = categories.firstOrNull { it.id == state.fields.form.categoryId }

    val selectedWallet: Wallet?
        get() = wallets.firstOrNull { it.id == state.fields.form.walletId }

    val selectedDestination: Wallet?
        get() = wallets.firstOrNull { it.id == state.fields.form.toWalletId }

    val draft: RecurringDraft
        get() {
            val form = state.fields.form

            return RecurringDraft(
                type = form.type,
                amount = amount,
                categoryId = form.categoryId,
                walletId = form.walletId,
                toWalletId = form.toWalletId,
                memo = form.memo,
                frequency = form.frequency,
                month = form.month,
                day = form.day,
                holidayShift = form.holidayShift,
                closingDay = if (canUseClosingDay) form.closingDay else null,
                fee = if (form.type == Entry.Kind.transfer) fee else 0,
                finalAmount = finalAmount ?: 0,
                billShift = if (billRecurring == null) 0 else form.billShift,
                startDate = form.startDate,
                endDate = scheduledEndDate,
                remindDaysBefore = form.remindDaysBefore,
            )
        }

    val suggestedHolidayShift: HolidayShift
        get() {
            if (state.fields.form.type == Entry.Kind.transfer) {
                return HolidayShift.next
            }

            val glyph = selectedCategory?.let { icon(it.iconId) }?.glyph

            return when (glyph) {
                Icon.Glyph.salary, Icon.Glyph.bonus -> HolidayShift.previous
                Icon.Glyph.home, Icon.Glyph.utility, Icon.Glyph.phone -> HolidayShift.next
                else -> HolidayShift.none
            }
        }

    fun recurring(
        endDate: LocalDate?,
        finalAmount: Int?,
    ): Recurring {
        val form = state.fields.form

        return Recurring(
            type = form.type,
            amount = amount,
            categoryId = null,
            walletId = form.walletId ?: Identifier(),
            toWalletId = form.toWalletId,
            frequency = form.frequency,
            month = if (form.frequency == Recurring.Frequency.yearly) form.month else null,
            day = form.day,
            holidayShift = form.holidayShift,
            finalAmount = finalAmount,
            startDate = form.startDate,
            endDate = endDate,
            createdAt = Instant.EPOCH,
            updatedAt = Instant.EPOCH,
        )
    }

    val previewRow: RecurringRow
        get() {
            val isTransfer = state.fields.form.type == Entry.Kind.transfer

            val schedule = RecurringText.schedule(
                frequency = state.fields.form.frequency,
                month = state.fields.form.month,
                day = state.fields.form.day,
            )

            val name = state.fields.form.memo.trim()
            val destination = if (isTransfer) selectedDestination?.name else null
            val place = listOfNotNull(selectedWallet?.name, destination).joinToString(" → ")

            val icon = if (isTransfer) {
                selectedWallet?.let { icon(it.iconId) }
            } else {
                selectedCategory?.let { icon(it.iconId) }
            }

            val next = recurring(
                endDate = scheduledEndDate,
                finalAmount = null,
            ).nextDate(onOrAfter = input.today)

            val closing = if (canUseClosingDay) {
                state.fields.form.closingDay?.let(RecurringText::closingNote)
            } else {
                null
            }

            return RecurringRow(
                id = input.editingId ?: Identifier(),
                title = name.ifEmpty {
                    selectedCategory?.name
                        ?: RecurringListModel.title(state.fields.form.type)
                },
                schedule = RecurringText.detail(
                    schedule = schedule,
                    holiday = RecurringText.holidayNote(state.fields.form.holidayShift),
                ),
                place = place.ifEmpty { null },
                amount = if (isCardBill) null else amount,
                type = state.fields.form.type,
                icon = icon,
                next = next,
                closing = closing,
            )
        }

    internal val isEditing: Boolean
        get() = input.editingId != null

    internal fun message(problem: RecurringDraft.Problem): String = when (problem) {
        RecurringDraft.Problem.amountNotPositive -> "金額を入れてください"
        RecurringDraft.Problem.missingCategory -> "カテゴリを選んでください"
        RecurringDraft.Problem.missingWallet -> "${walletTitle}を選んでください"
        RecurringDraft.Problem.missingDestination -> "${EntryText.destinationTitle}を選んでください"
        RecurringDraft.Problem.sameWallet -> "振替元と振替先を別にしてください"
        RecurringDraft.Problem.endBeforeStart -> "終わりを始まりより後にしてください"
        else -> ModelTask.saveFailed
    }

    internal val problem: String?
        get() = draft.problems.firstOrNull()?.let { message(it) }

    internal val isChanged: Boolean
        get() = input.baseline?.let { it != draft } ?: false
}
