import Core
import Foundation
import Store

public extension EntryModel {
    func apply(_ template: EntryTemplate) {
        select(template.type)
        setCategory(template.categoryId)
        state.category.tagId = output.recordableTagId(of: template)
        setWallet(template.walletId)
        state.fields.filled.templateId = template.id

        let billMonth = output.billRecurring?.billMonth(
            for: state.payment.date,
            shift: template.billShift
        )

        state.submodels.payment.setBillMonth(billMonth)

        if let memo = Self.filledMemo(of: template) {
            state.fields.memo = memo
        }

        if let amount = template.amount {
            state.keypad.setAmount(amount)
        }
    }

    func reloadTemplates() async {
        do {
            input.allTemplates = try await dependencies.database.templates()
        } catch {
            report(error)
        }
    }

    func newTemplateModel() -> TemplateEditModel {
        let templateType: Entry.Kind = state.fields.type == .income ? .income : .expense
        let amount = output.amount

        let draft = EntryTemplateDraft(
            name: "",
            type: templateType,
            amount: amount > 0 ? amount : nil,
            categoryId: state.category.id,
            tagId: state.category.tagId,
            walletId: state.payment.walletId,
            memo: state.fields.memo
        )

        return TemplateEditModel(
            parts: dependencies,
            draft: draft
        )
    }
}

extension EntryModel {
    static func filledMemo(of template: EntryTemplate) -> String? {
        template.memo.flatMap { $0.isEmpty ? nil : $0 }
    }
}

public extension EntryModel.Output {
    var templates: [EntryTemplate] {
        input.allTemplates.filter { $0.type == state.fields.type }
    }

    func isApplied(_ template: EntryTemplate) -> Bool {
        let memo = state.fields.memo
        let amountMatches = template.amount.map { $0 == amount } ?? true
        let memoMatches = EntryModel.filledMemo(of: template).map { $0 == memo } ?? true

        return template.id == state.fields.filled.templateId
            && template.type == state.fields.type
            && template.categoryId == state.category.id
            && recordableTagId(of: template) == state.category.tagId
            && template.walletId == state.payment.walletId
            && memoMatches
            && amountMatches
    }

    func recordableTagId(of template: EntryTemplate) -> EntryTag.ID? {
        allTags.first { $0.id == template.tagId && $0.archivedAt == nil }?.id
    }
}
