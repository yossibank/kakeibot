import Core
@testable import FeatureModels
import Foundation
import Store
import Testing

extension EntryModelTests {
    @Test
    func showsDeckWithItsDirectionAndKeypadTarget() async throws {
        let model = try await Self.newModel()
        model.select(.transfer)
        model.resetDeck()

        model.show(.fee)
        let fee = model.state.presented.screen
        let feeTarget = model.state.keypad.target
        model.show(.transfer)

        #expect(fee.deck == .fee)
        #expect(fee.isForward)
        #expect(feeTarget == .fee)
        #expect(model.state.presented.screen.deck == .transfer)
        #expect(!model.state.presented.screen.isForward)
        #expect(model.state.keypad.target == .amount)
    }

    @Test
    func resetsDeckToFirstFieldOfType() async throws {
        let model = try await Self.newModel()
        model.show(.date)
        model.select(.transfer)
        model.enter(.fee)

        model.resetDeck()

        #expect(model.state.presented.screen.deck == .transfer)
        #expect(model.state.keypad.target == .amount)
    }

    @Test
    func startsFromFirstFieldWhenTypeChanges() async throws {
        let model = try await Self.newModel()
        model.show(.date)

        model.select(.transfer)
        let transfer = model.state.presented.screen.deck
        model.show(.amount)
        model.select(.income)

        #expect(transfer == .transfer)
        #expect(model.state.presented.screen.deck == .category)
    }

    @Test
    func placesDeckWithoutChangingKeypadTarget() async throws {
        let model = try await Self.newModel()
        model.select(.transfer)

        model.place(.fee)

        #expect(model.state.presented.screen.deck == .fee)
        #expect(model.state.keypad.target == .amount)
    }

    @Test
    func endsWalletEditingWhenWalletDeckOpensAgain() async throws {
        let model = try await Self.newModel()
        model.show(.wallet(.source))
        model.state.presented.screen.wallets.isEditing = true

        model.show(.wallet(.source))
        let kept = model.state.presented.screen.wallets.isEditing
        model.show(.amount)
        let left = model.state.presented.screen.wallets.isEditing
        model.show(.wallet(.source))

        #expect(kept)
        #expect(left)
        #expect(!model.state.presented.screen.wallets.isEditing)
    }

    @Test
    func showsPageOfSelectedCategory() async throws {
        let model = try await Self.newModel()
        var added: EntryCategory.ID?

        for index in 0..<EntryModel.categoriesPerPage {
            let editor = model.newCategoryModel()
            editor.state.fields.name = "追加\(index)"
            added = try #require(await editor.save()).id
        }

        try await model.addCategory(#require(added))
        model.showSelectedCategory()
        let page = model.state.presented.screen.categoryPage
        model.setCategory(model.output.categories.first?.id)
        model.showSelectedCategory()

        #expect(model.output.categoryPages.count > 1)
        #expect(page == model.output.categoryPages.count - 1)
        #expect(model.state.presented.screen.categoryPage == 0)
    }

    @Test
    func choosesAddedWalletAfterWalletSheetOnce() async throws {
        let model = try await Self.newModel()
        let editor = model.newWalletModel()
        editor.state.fields.name = "へそくり"
        let wallet = try #require(await editor.save())

        model.open(.newWallet(.source))
        let opened = model.state.presented.overlay.current?.sheet
        model.receive(wallet, as: .source)
        model.closeSheet()
        await model.reloadAfterSheet()
        let chosen = model.state.outcome
        await model.reloadAfterSheet()

        #expect(opened == .newWallet(.source))
        #expect(model.state.payment.walletId == wallet.id)
        #expect(chosen.value == .walletChosen)
        #expect(model.state.outcome == chosen)
    }

    @Test
    func skipsWalletsAfterOtherSheets() async throws {
        let model = try await Self.newModel()
        let before = model.state.payment.walletId

        model.open(.newCategory)
        model.closeSheet()
        await model.reloadAfterSheet()

        #expect(model.state.payment.walletId == before)
        #expect(model.state.outcome.value == nil)
    }

    @Test
    func holdsMenuMemoAndDiscardConfirmation() async throws {
        let model = try await Self.newModel()
        let category = try #require(model.output.categories.first)

        model.openMenu(for: category)
        model.editMemo(true)
        let menu = model.state.presented.overlay.current
        let isEditingMemo = model.state.presented.screen.isEditingMemo
        model.confirmDiscard()
        let discard = model.state.presented.overlay.current
        model.closeMenu()
        model.editMemo(false)

        #expect(menu?.menuCategory == category)
        #expect(isEditingMemo)
        #expect(discard == .discard)
        #expect(discard?.menuCategory == nil)
        #expect(model.state.presented.overlay[.discard])
        #expect(!model.state.presented.screen.isEditingMemo)
    }

    @Test
    func keepsOneShownAtATime() async throws {
        let model = try await Self.newModel()
        let category = try #require(model.output.categories.first)

        model.openMenu(for: category)
        model.open(.editCategory(category))
        let sheet = model.state.presented.overlay.current
        model.state.presented.overlay[.discard] = false
        let kept = model.state.presented.overlay.current
        model.closeSheet()

        #expect(sheet == .sheet(.editCategory(category)))
        #expect(sheet?.menuCategory == nil)
        #expect(kept == .sheet(.editCategory(category)))
        #expect(model.state.presented.overlay.current == nil)
    }

    @Test
    func opensAndShowsBillsOfWalletDeck() async throws {
        let model = try await Self.newModel()

        model.openBills(true)
        model.showBills(true)
        let shown = model.state.presented.screen.wallets
        model.openBills(false)

        #expect(shown.isBillOpen)
        #expect(shown.isBillShown)
        #expect(!model.state.presented.screen.wallets.isBillOpen)
        #expect(model.state.presented.screen.wallets.isBillShown)
    }
}
