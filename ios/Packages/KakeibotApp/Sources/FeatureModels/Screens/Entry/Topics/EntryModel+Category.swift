import Core
import Foundation
import Store

public extension EntryModel {
    enum CategoryCell: Hashable {
        case category(EntryCategory)
        case add
        case edit
    }

    struct HiddenCategory: Hashable, Sendable {
        public let id: EntryCategory.ID
        public let wasSelected: Bool
    }
}

public extension EntryModel {
    static let categoriesPerPage = 15

    func addCategory(_ id: EntryCategory.ID) async {
        await reloadCategories(selecting: id)
        state.outcome.send(.categoryAdded)
    }

    func reloadCategories(selecting id: EntryCategory.ID? = nil) async {
        do {
            input.options = try await dependencies.database.entryOptions()
            input.history = try await dependencies.database.entryList()

            if let id {
                setCategory(id)
            } else if !output.categories.contains(where: { $0.id == state.category.id }) {
                setCategory(output.categories.first?.id)
            }
        } catch {
            report(error)
        }
    }

    func newCategoryModel() -> CategoryEditModel {
        let kind: EntryCategory.Kind = state.fields.type == .income ? .income : .expense

        return CategoryEditModel(
            parts: dependencies,
            kind: kind
        )
    }

    func editCategoryModel(_ category: EntryCategory) -> CategoryEditModel {
        CategoryEditModel(
            parts: dependencies,
            kind: category.kind,
            editing: category.id
        )
    }

    func restore(_ deletion: Deletion) async {
        do {
            try await dependencies.database.restore(deletion, at: dependencies.clock.now)
            await reloadCategories()
            await reloadTemplates()
        } catch {
            state.notices.error.show(Self.restoreFailedMessage, for: error)
        }
    }

    @discardableResult
    func hideCategory(_ category: EntryCategory) async -> HiddenCategory? {
        let hidden = HiddenCategory(
            id: category.id,
            wasSelected: category.id == state.category.id
        )

        do {
            try await dependencies.database.setHidden(
                category.id,
                isHidden: true,
                at: dependencies.clock.now
            )

            await reloadCategories()
            state.notices.hiddenCategory.show(hidden)

            return hidden
        } catch {
            report(error)
            state.notices.hiddenCategory.dismiss()
            return nil
        }
    }

    func showCategory(_ hidden: HiddenCategory) async {
        do {
            try await dependencies.database.setHidden(
                hidden.id,
                isHidden: false,
                at: dependencies.clock.now
            )

            await reloadCategories(selecting: hidden.wasSelected ? hidden.id : nil)
            state.outcome.send(.categoryMoved)
        } catch {
            state.notices.error.show(Self.restoreFailedMessage, for: error)
        }
    }

    func childParts() -> ScreenParts {
        dependencies
    }
}

private extension EntryModel {
    static let restoreFailedMessage = "元に戻せませんでした"
}

public extension EntryModel.CategoryCell {
    var categoryId: EntryCategory.ID? {
        if case let .category(category) = self {
            category.id
        } else {
            nil
        }
    }
}

public extension EntryModel.Output {
    var categories: [EntryCategory] {
        categories(for: state.fields.type)
    }

    var categoryKind: EntryCategory.Kind {
        state.fields.type == .income ? .income : .expense
    }

    var categoryPages: [[EntryModel.CategoryCell]] {
        let cells = categories.map(EntryModel.CategoryCell.category) + [.add, .edit]
        let size = EntryModel.categoriesPerPage

        return stride(from: 0, to: cells.count, by: size).map { start in
            Array(cells[start..<min(start + size, cells.count)])
        }
    }

    var selectedCategory: EntryCategory? {
        categories.first { $0.id == state.category.id }
    }

    var tags: [EntryTag] {
        state.category.tags(in: allTags)
    }

    func icon(for category: EntryCategory) -> Icon? {
        input.options?.icons[category.iconId]
    }

    func icon(for template: EntryTemplate) -> Icon? {
        category(of: template).flatMap(icon(for:))
    }

    func category(of template: EntryTemplate) -> EntryCategory? {
        allCategories.first { $0.id == template.categoryId }
    }

    func category(of entry: Entry) -> EntryCategory? {
        categories.first { $0.id == entry.categoryId }
    }
}

extension EntryModel.Output {
    var allCategories: [EntryCategory] {
        let options = input.options
        let own = (options?.expenseCategories ?? []) + (options?.incomeCategories ?? [])
        return own + (options?.sharedCategories ?? [])
    }

    var allTags: [EntryTag] {
        (input.options?.tags ?? []) + (input.options?.sharedTags ?? [])
    }

    func categories(for type: Entry.Kind) -> [EntryCategory] {
        categories(for: type, walletId: state.payment.walletId)
    }

    func categories(
        for type: Entry.Kind,
        walletId: Wallet.ID?
    ) -> [EntryCategory] {
        let categories = switch type {
        case .expense: offeredCategories(of: .expense, walletId: walletId)
        case .income: offeredCategories(of: .income, walletId: walletId)
        case .transfer: [EntryCategory]()
        }

        guard isEditing else {
            return categories
        }

        let ids = Set([state.category.id, state.category.byType[type]].compactMap(\.self))

        let kept = ids
            .compactMap { input.history?.categories[$0] }
            .filter { kept in
                kept.kind.rawValue == type.rawValue
                    && !categories.contains { $0.id == kept.id }
            }

        return (categories + kept).sorted { $0.sortOrder < $1.sortOrder }
    }
}

private extension EntryModel.Output {
    func walletCategories(of walletId: Wallet.ID?) -> [EntryCategory] {
        let categories = input.options?.sharedCategories ?? []

        return categories.filter { category in
            category.walletId != nil && category.walletId == walletId
        }
    }

    func offeredCategories(
        of kind: EntryCategory.Kind,
        walletId: Wallet.ID?
    ) -> [EntryCategory] {
        let shared = walletCategories(of: walletId)

        guard shared.isEmpty else {
            return shared.filter { $0.kind == kind }
        }

        return switch kind {
        case .expense: input.options?.expenseCategories ?? []
        case .income: input.options?.incomeCategories ?? []
        }
    }
}
