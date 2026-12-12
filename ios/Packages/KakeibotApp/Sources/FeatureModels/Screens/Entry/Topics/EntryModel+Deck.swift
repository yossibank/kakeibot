import Core
import Foundation
import Observation
import Store

public extension EntryModel {
    func show(_ next: EntryModel.Deck) {
        let isNew = next != state.presented.screen.deck
        let type = state.fields.type

        state.presented.screen.isForward = next.order(for: type) >= state.presented.screen.deck
            .order(for: type)

        state.presented.screen.deck = next

        if isNew, case .wallet = next {
            state.presented.screen.wallets = EntryModel.WalletDeck()
        }

        enter(next == .fee ? .fee : .amount)
    }

    func place(_ deck: EntryModel.Deck) {
        if state.presented.screen.deck != deck {
            state.presented.screen.deck = deck
        }
    }

    func resetDeck() {
        state.presented.screen.deck = EntryModel.Deck.start(for: state.fields.type)
        enter(.amount)
    }

    func showCategoryPage(_ page: Int?) {
        if state.presented.screen.categoryPage != page {
            state.presented.screen.categoryPage = page
        }
    }

    func closeSheet() {
        if let sheet = state.presented.overlay.current?.sheet {
            state.presented.overlay.close(.sheet(sheet))
        }
    }

    func editMemo(_ isEditing: Bool) {
        if state.presented.screen.isEditingMemo != isEditing {
            state.presented.screen.isEditingMemo = isEditing
        }
    }

    func openMenu(for category: EntryCategory) {
        state.presented.overlay.show(.menu(category))
    }

    func closeMenu() {
        if let category = state.presented.overlay.current?.menuCategory {
            state.presented.overlay.close(.menu(category))
        }
    }

    func toggleWalletEditing() {
        state.presented.screen.wallets.isEditing.toggle()
    }

    func openBills(_ isOpen: Bool) {
        if state.presented.screen.wallets.isBillOpen != isOpen {
            state.presented.screen.wallets.isBillOpen = isOpen
        }
    }

    func showBills(_ isShown: Bool) {
        if state.presented.screen.wallets.isBillShown != isShown {
            state.presented.screen.wallets.isBillShown = isShown
        }
    }

    func open(_ sheet: EntryModel.Sheet) {
        state.presented.overlay.show(.sheet(sheet))
        state.presented.screen.reloadsWallets = sheet.isWallet
    }

    func confirmDiscard() {
        state.presented.overlay.show(.discard)
    }
}
