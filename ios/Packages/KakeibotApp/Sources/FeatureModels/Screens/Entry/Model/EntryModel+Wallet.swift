import Core
import Foundation
import Store

public extension EntryModel {
    struct WalletSection {
        public let kind: Wallet.Kind
        public let wallets: [Wallet]
    }

    enum WalletRole: Hashable, Sendable {
        case source
        case destination
    }

    struct AddedWallet: Equatable, Sendable {
        public let wallet: Wallet
        public let role: WalletRole

        public init(
            wallet: Wallet,
            role: WalletRole
        ) {
            self.wallet = wallet
            self.role = role
        }
    }
}

public extension EntryModel {
    func choose(
        _ id: Wallet.ID,
        as role: WalletRole
    ) {
        switch role {
        case .source: setWallet(id)
        case .destination: setDestination(id)
        }
    }

    func reloadAfterSheet(
        wallets needsWallets: Bool,
        adding added: AddedWallet?
    ) async {
        await reloadCategories()
        await reloadTemplates()

        guard needsWallets else {
            return
        }

        await reloadWallets()

        if let added {
            choose(added.wallet.id, as: added.role)
            state.outcome.send(.walletChosen)
        }
    }

    func newWalletModel() -> WalletEditModel {
        WalletEditModel(parts: dependencies)
    }

    func editWalletModel(_ id: Wallet.ID) -> WalletEditModel {
        WalletEditModel(parts: dependencies, editing: id)
    }

    func reloadWallets() async {
        do {
            input.options = try await dependencies.database.entryOptions()
            input.history = try await dependencies.database.entryList()

            let wallets = output.wallets
            let toWalletId = state.payment.toWalletId

            if !wallets.contains(where: { $0.id == state.payment.walletId }) {
                setWallet(wallets.first { $0.id != toWalletId }?.id ?? wallets.first?.id)
            }

            if state.fields.type == .transfer {
                if !output.wallets.contains(where: { $0.id == state.payment.toWalletId }) {
                    setDestination(nil)
                }

                chooseDestination()
            }

            updateToday()
        } catch {
            report(error)
        }
    }

    internal func loadHistory() async throws {
        input.history = try await dependencies.database.latestEntryList()
        updateToday()
    }

    func updateToday() {
        setToday(dependencies.clock.today)
    }

    func setToday(_ today: LocalDate) {
        if input.today != today {
            input.today = today
        }
    }

    func observeHistory() async {
        do {
            for try await list in dependencies.database.entryListUpdates() {
                guard
                    !state.closing.hasBegun,
                    list != input.history
                else {
                    continue
                }

                input.history = list
                updateToday()
            }
        } catch {
            report(error)
        }
    }

    func setWallet(_ id: Wallet.ID?) {
        let categories = output.categories(for: state.fields.type, walletId: id)
        let allCategories = output.allCategories
        let allTags = output.allTags

        guard state.payment.setWallet(id),
              let categoryId = state.category.id,
              let current = allCategories.first(where: { $0.id == categoryId }),
              !categories.contains(where: { $0.id == categoryId })
        else {
            return
        }

        let tagName = allTags.first { $0.id == state.category.tagId }?.name
        let fitted = categories.first { $0.name == current.name } ?? categories.first

        state.category.select(fitted?.id)
        state.category.tagId = state.category.tags(in: allTags).first { $0.name == tagName }?.id
    }
}

public extension EntryModel.Output {
    var wallets: [Wallet] {
        let wallets = input.options?.wallets ?? []

        guard isEditing else {
            return wallets
        }

        let kept = [state.payment.walletId, state.payment.toWalletId]
            .compactMap(\.self)
            .filter { id in !wallets.contains { $0.id == id } }
            .compactMap { input.history?.wallets[$0] }

        return (wallets + kept).sorted { $0.sortOrder < $1.sortOrder }
    }

    var walletSections: [EntryModel.WalletSection] {
        Wallet.Kind.allCases.compactMap { kind in
            let wallets = wallets.filter { $0.kind == kind }

            return wallets.isEmpty
                ? nil
                : EntryModel.WalletSection(kind: kind, wallets: wallets)
        }
    }

    var walletName: String {
        wallet(state.payment.walletId)?.name ?? walletTitle
    }

    var walletTitle: String {
        state.fields.type.walletTitle
    }

    var isUsualWallet: Bool {
        state.fields.type == .transfer || state.payment.walletId == usualWalletId
    }

    func icon(for wallet: Wallet) -> Icon? {
        input.options?.icons[wallet.iconId]
    }

    func isShared(_ wallet: Wallet) -> Bool {
        input.options?.sharedWalletIds.contains(wallet.id) ?? false
    }

    func wallet(_ id: Wallet.ID?) -> Wallet? {
        wallets.first { $0.id == id }
    }
}

extension EntryModel.Output {
    var usualWalletId: Wallet.ID? {
        let recent = recentWalletIds[state.fields.type]
        return wallets.contains { $0.id == recent } ? recent : wallets.first?.id
    }

    static func isFee(
        _ entry: Entry,
        of editingId: Entry.ID?
    ) -> Bool {
        guard let editingId else {
            return false
        }

        return entry.transferId == editingId
    }
}

private extension EntryModel.Output {
    var recentWalletIds: [Entry.Kind: Wallet.ID] {
        recentWalletsCache.value {
            latestWalletIds
        }
    }

    var latestWalletIds: [Entry.Kind: Wallet.ID] {
        let entries = (input.history?.entries ?? [])
            .filter { $0.type != .transfer && $0.transferId == nil }
            .sorted { $0.createdAt > $1.createdAt }

        var ids: [Entry.Kind: Wallet.ID] = [:]

        for entry in entries where ids[entry.type] == nil {
            ids[entry.type] = entry.walletId
        }

        return ids
    }
}

extension EntryModel.BillChoice: Identifiable {
    public var id: LocalDate {
        date
    }
}

extension EntryModel.WalletSection: Identifiable {
    public var id: Wallet.Kind {
        kind
    }
}
