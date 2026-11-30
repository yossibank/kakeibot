import Core
import Foundation
import Observation
import Store

public extension RecordsModel {
    func select(_ ids: Set<Entry.ID>) {
        if state.fields.selection != ids {
            state.fields.selection = ids
        }
    }

    func finishSelecting() {
        if state.fields.selection != nil {
            state.fields.selection = nil
        }
    }

    func toggleItems(of id: Entry.ID) {
        if state.presented.openItemIds.contains(id) {
            state.presented.openItemIds.remove(id)
        } else {
            state.presented.openItemIds.insert(id)
        }
    }

    func clearFilter() {
        state.fields.filter = EntryFilter()
    }
}

public extension RecordsModel.Output {
    var batchWallets: [Wallet] {
        input.list.value?.filterWallets ?? []
    }

    var isMonthHiddenByFilter: Bool {
        guard
            !state.fields.filter.isEmpty,
            days.isEmpty,
            let list = input.list.value
        else {
            return false
        }

        return list.days.contains { period.contains($0.date) }
    }

    var isSearchHiddenByFilter: Bool {
        searchHiddenCount > 0
    }

    var filterTagCategories: [EntryCategory] {
        let categories = input.list.value?.filterCategories ?? []
        let chosen = state.fields.filter.categoryIds
        return chosen.isEmpty ? categories : categories.filter { chosen.contains($0.id) }
    }

    var shownFilterTagIds: Set<EntryTag.ID> {
        Set(filterTagCategories.flatMap { filterTags(in: $0.id) }.map(\.id))
    }

    var shownEntryCount: Int {
        let isSearched = state.fields.isSearching && !EntrySearch(state.fields.searchText).isEmpty
        return Self.entryCount(in: isSearched ? searchDays : days)
    }

    var shownEntryIDs: [Entry.ID] {
        let shown = state.fields.isSearching ? searchDays : days
        return shown.flatMap(\.entries).map(\.id)
    }

    func batchCategories(for type: Entry.Kind) -> [EntryCategory] {
        let categories = input.list.value?.filterCategories ?? []
        return categories.filter { $0.kind.rawValue == type.rawValue }
    }

    func batchType(of ids: Set<Entry.ID>) -> Entry.Kind? {
        let types = Set(selectedEntries(ids).map(\.type))

        guard
            types.count == 1,
            let type = types.first,
            type != .transfer
        else {
            return nil
        }

        return type
    }

    func batchCategoryBlock(of ids: Set<Entry.ID>) -> String? {
        let types = Set(selectedEntries(ids).map(\.type))

        if types.isEmpty {
            return Self.emptySelectionBlock
        }

        if types.contains(.transfer) {
            return "振替を含むので、カテゴリはまとめて変えられません"
        }

        if types.count > 1 {
            return "支出と収入が混ざっているので、カテゴリはまとめて変えられません"
        }

        return nil
    }

    func batchWalletBlock(of ids: Set<Entry.ID>) -> String? {
        let types = Set(selectedEntries(ids).map(\.type))

        if types.isEmpty {
            return Self.emptySelectionBlock
        }

        if types.contains(.transfer) {
            return "振替を含むので、口座はまとめて変えられません"
        }

        return nil
    }

    func batchDeleteBlock(of ids: Set<Entry.ID>) -> String? {
        ids.isEmpty ? Self.emptySelectionBlock : nil
    }

    func filterCategories(of kind: EntryCategory.Kind) -> [EntryCategory] {
        (input.list.value?.filterCategories ?? []).filter { $0.kind == kind }
    }

    func chosenCategoryCount(of kind: EntryCategory.Kind) -> Int {
        filterCategories(of: kind)
            .filter { state.fields.filter.categoryIds.contains($0.id) }
            .count
    }

    func filterTags(in categoryId: EntryCategory.ID) -> [EntryTag] {
        (input.list.value?.filterTags ?? []).filter { $0.categoryId == categoryId }
    }

    func isSelected(
        _ day: EntryDay,
        in selection: Set<Entry.ID>
    ) -> Bool {
        !day.entries.isEmpty && day.entries.allSatisfy { entry in
            selection.contains(entry.id)
        }
    }

    func toggling(
        _ id: Entry.ID,
        in selection: Set<Entry.ID>
    ) -> Set<Entry.ID> {
        selection.contains(id) ? selection.subtracting([id]) : selection.union([id])
    }

    func toggling(
        _ day: EntryDay,
        in selection: Set<Entry.ID>
    ) -> Set<Entry.ID> {
        let ids = day.entries.map(\.id)
        return isSelected(day, in: selection) ? selection.subtracting(ids) : selection.union(ids)
    }

    func selectingAllShown(in selection: Set<Entry.ID>) -> Set<Entry.ID> {
        selection.union(shownEntryIDs)
    }

    func selectsAllShown(_ selection: Set<Entry.ID>) -> Bool {
        let shown = shownEntryIDs
        return !shown.isEmpty && selection.isSuperset(of: shown)
    }
}

private extension RecordsModel.Output {
    static let emptySelectionBlock = "記録を選んでください"

    func selectedEntries(_ ids: Set<Entry.ID>) -> [Entry] {
        let entries = input.list.value?.entries ?? []
        return entries.filter { ids.contains($0.id) }
    }
}
