import Core
import Foundation

public extension EntryItemListModel {
    static let freeReceiptLimit = 3
    static let receiptCountFailedMessage = "記録は保存しましたが、レシートの回数を数えられませんでした"
    static let itemNameFailedMessage = "記録は保存しましたが、直した品名を覚えられませんでした"
}

extension EntryItemListModel {
    func take(
        _ reading: ReceiptReading,
        from store: String
    ) {
        if reading.items.isEmpty {
            state.receipt.forgetReadNames()
        } else {
            state.receipt.list = reading.items
            state.receipt.taxIncluded = reading.taxIncluded
        }

        state.receipt.store = store.isEmpty ? nil : store
        state.receipt.isRead = true
    }

    func hideReceiptGuide() async {
        do {
            try await dependencies.database.setSetting(.receiptGuideHidden, to: true)
            input.receiptGuideHidden = true
        } catch {
            state.notices.report(error)
        }
    }

    func rememberedNames(at store: String) async -> [String: String] {
        guard !store.isEmpty else {
            return [:]
        }

        do {
            return try await dependencies.database.itemNames(at: store)
        } catch {
            state.notices.report(error)
            return [:]
        }
    }

    func dropReading() {
        state.receipt.isRead = false
    }

    func finishReceipt() async {
        await rememberNames()

        guard state.receipt.isRead else {
            return
        }

        dropReading()

        do {
            try await dependencies.database.countReceiptSave()
            input.receiptSavedCount += 1
        } catch {
            state.notices.error.show(Self.receiptCountFailedMessage)
        }
    }
}

private extension EntryItemListModel {
    func rememberNames() async {
        guard let store = state.receipt.store else {
            return
        }

        let now = dependencies.clock.now

        for item in state.receipt.list {
            guard let read = item.readName else {
                continue
            }

            do {
                if item.trimmedName == read {
                    try await dependencies.database.forgetItemName(for: read, at: store)
                } else {
                    try await dependencies.database.rememberItemName(
                        item.trimmedName,
                        for: read,
                        at: store,
                        on: now
                    )
                }
            } catch {
                state.notices.error.show(Self.itemNameFailedMessage)
                return
            }
        }
    }
}
