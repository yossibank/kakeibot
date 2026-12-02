import Core
import Foundation
import Store
import Testing

struct WidgetEntryWriteTests {
    @Test
    func recordsTemplateAndRemembersEntry() async throws {
        let setup = try await Setup()

        let template = try await setup.database.saveTemplate(setup.draft, at: setup.now)

        let entry = try await setup.database.recordFromWidget(
            template.id,
            on: setup.today,
            at: setup.now
        )

        let saved = try await setup.database.entry(entry.id)
        let remembered = try await setup.database.setting(.widgetEntry)

        #expect(saved?.amount == 980)
        #expect(saved?.date == setup.today)
        #expect(saved?.templateId == template.id)
        #expect(remembered?.entryId == entry.id)
    }

    @Test
    func undoDeletesEntryAndForgetsIt() async throws {
        let setup = try await Setup()

        let template = try await setup.database.saveTemplate(setup.draft, at: setup.now)

        let entry = try await setup.database.recordFromWidget(
            template.id,
            on: setup.today,
            at: setup.now
        )

        try await setup.database.undoWidgetEntry(entry.id, at: StoreFixture.now)
        let deleted = try await setup.database.entry(entry.id)
        let remembered = try await setup.database.setting(.widgetEntry)

        #expect(deleted == nil)
        #expect(remembered == nil)
    }

    @Test
    func dropsArchivedTagOfTemplate() async throws {
        let setup = try await Setup()
        let food = try #require(setup.draft.categoryId)
        let tagDraft = EntryTagDraft(name: "朝ごはん")
        let tag = try await setup.database.saveTags([tagDraft], for: food, at: setup.now)[0]
        var draft = setup.draft
        draft.tagId = tag.id

        let template = try await setup.database.saveTemplate(draft, at: setup.now)

        let kept = try await setup.database.recordFromWidget(
            template.id,
            on: setup.today,
            at: setup.now
        )

        _ = try await setup.database.saveTags([], for: food, at: setup.now)

        let dropped = try await setup.database.recordFromWidget(
            template.id,
            on: setup.today,
            at: setup.now
        )

        #expect(kept.tagId == tag.id)
        #expect(dropped.tagId == nil)
    }

    @Test
    func buildsDraftWithoutArchivedTag() async throws {
        let setup = try await Setup()
        let food = try #require(setup.draft.categoryId)
        let tagDraft = EntryTagDraft(name: "朝ごはん")
        let tag = try await setup.database.saveTags([tagDraft], for: food, at: setup.now)[0]
        var draft = setup.draft
        draft.tagId = tag.id

        let template = try await setup.database.saveTemplate(draft, at: setup.now)
        let before = try await setup.database.entryDraft(for: template, on: setup.today)
        _ = try await setup.database.saveTags([], for: food, at: setup.now)
        let after = try await setup.database.entryDraft(for: template, on: setup.today)

        #expect(before?.tagId == tag.id)
        #expect(after?.tagId == nil)
        #expect(after?.templateId == template.id)
    }

    @Test
    func buildsDraftWithShiftedBillMonth() async throws {
        let setup = try await Setup()
        let bill = try await setup.database.insertCardBill(at: setup.now)
        var draft = setup.draft
        draft.walletId = bill.toWalletId
        draft.billShift = 1

        let template = try await setup.database.saveTemplate(draft, at: setup.now)
        let entryDraft = try await setup.database.entryDraft(for: template, on: setup.today)

        #expect(entryDraft?.billMonth != nil)
        #expect(entryDraft?.billMonth == bill.billMonth(for: setup.today, shift: 1))
    }

    @Test
    func buildsDraftWithoutBillMonthForUsualBill() async throws {
        let setup = try await Setup()
        let bill = try await setup.database.insertCardBill(at: setup.now)
        var draft = setup.draft
        draft.walletId = bill.toWalletId

        let template = try await setup.database.saveTemplate(draft, at: setup.now)
        let entryDraft = try await setup.database.entryDraft(for: template, on: setup.today)

        #expect(entryDraft != nil)
        #expect(entryDraft?.billMonth == nil)
    }

    @Test
    func undoRestoresNoSpendDayClearedByWidget() async throws {
        let setup = try await Setup()
        try await setup.database.markNoSpendDay(setup.today, at: setup.now)

        let template = try await setup.database.saveTemplate(setup.draft, at: setup.now)

        let entry = try await setup.database.recordFromWidget(
            template.id,
            on: setup.today,
            at: setup.now
        )

        let cleared = try setup.database.snapshot().noSpendDays
        try await setup.database.undoWidgetEntry(entry.id, at: StoreFixture.now)
        let restored = try setup.database.snapshot().noSpendDays
        let remembered = try await setup.database.setting(.widgetEntry)

        #expect(cleared.isEmpty)
        #expect(restored.map(\.date) == [setup.today])
        #expect(remembered == nil)
    }

    @Test
    func readsBothWidgetRecordForms() throws {
        let id = Entry.ID()
        let date = try #require(LocalDate("2026-10-03"))
        let expected = WidgetRecord(entryId: id, clearedNoSpendDate: date)

        let plain = WidgetRecord(id.description)
        let withDate = WidgetRecord("\(id),2026-10-03")

        #expect(plain == WidgetRecord(entryId: id))
        #expect(withDate == expected)
    }

    @Test
    func rejectsTemplateWithoutAmount() async throws {
        let setup = try await Setup()
        var draft = setup.draft
        draft.amount = nil

        let template = try await setup.database.saveTemplate(draft, at: setup.now)

        await #expect(throws: AppDatabase.WidgetEntryError.amountMissing) {
            try await setup.database.recordFromWidget(template.id, on: setup.today, at: setup.now)
        }
    }
}

extension WidgetEntryWriteTests {
    struct Setup {
        let database: AppDatabase
        let now: Date
        let today: LocalDate
        let draft: EntryTemplateDraft
    }
}

extension WidgetEntryWriteTests.Setup {
    init() async throws {
        let database = try AppDatabase.inMemory()
        let now = Date(timeIntervalSince1970: 1_791_000_000)

        let today = try #require(
            LocalDate(
                year: 2026,
                month: 10,
                day: 3
            )
        )

        try database.insertDefaultsIfEmpty(at: now)

        let options = try await database.entryOptions()

        let draft = EntryTemplateDraft(
            name: "ランチ",
            type: .expense,
            amount: 980,
            categoryId: options.expenseCategories[0].id,
            walletId: options.wallets[0].id
        )

        self.init(
            database: database,
            now: now,
            today: today,
            draft: draft
        )
    }
}
