import Core
import Foundation
import Store

public extension EntryModel {
    static let recentEntryLimit = 3

    func applyRecent(_ entry: Entry) {
        if output.payment.wallet(entry.walletId) != nil {
            setWallet(entry.walletId)
        }

        if output.categories.contains(where: { $0.id == entry.categoryId }) {
            setCategory(entry.categoryId)
        }

        state.category.tagId = output.tags.first { tag in
            tag.id == entry.tagId && tag.archivedAt == nil
        }?.id

        if let memo = entry.memo,
           !memo.isEmpty {
            state.fields.memo = memo
        }

        state.keypad.setAmount(entry.amount)
    }
}

public extension EntryModel.Output {
    var recentEntries: [Entry] {
        let type = state.fields.type

        guard type != .transfer else {
            return []
        }

        let shown = Set(categories.map(\.id))

        let templateKeys = templates.map { template in
            Self.recentKey(
                categoryId: template.categoryId,
                amount: template.amount,
                memo: template.memo
            )
        }

        let editingId = input.editingId

        let entries = (input.history?.entries ?? [])
            .filter { entry in
                entry.type == type
                    && entry.recurringId == nil
                    && entry.transferId == nil
                    && entry.id != editingId
                    && entry.categoryId.map(shown.contains) == true
            }
            .sorted { $0.createdAt > $1.createdAt }

        var seen = Set(templateKeys)

        let unique = entries.filter { entry in
            let key = Self.recentKey(
                categoryId: entry.categoryId,
                amount: entry.amount,
                memo: entry.memo
            )

            return seen.insert(key).inserted
        }

        return Array(unique.prefix(EntryModel.recentEntryLimit))
    }
}

extension EntryModel.Output {
    static func recentKey(
        categoryId: EntryCategory.ID?,
        amount: Int?,
        memo: String?
    ) -> String {
        let category = categoryId.map { "\($0)" } ?? ""
        let amount = amount.map { "\($0)" } ?? ""
        return "\(category)>\(amount)>\(memo ?? "")"
    }
}
