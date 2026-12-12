import Core
import Store

public extension RecordsModel {
    struct AdjustmentRow: Equatable, Identifiable, Sendable {
        public let adjustment: Adjustment
        public let walletName: String

        public var refundTitle: String?
    }
}

public extension RecordsModel {
    @discardableResult
    func deleteAdjustment(_ id: Adjustment.ID) async -> Deletion? {
        do {
            let deletion = try await dependencies.database.deleteAdjustment(
                id,
                at: dependencies.clock.now
            )

            if let deletion {
                state.outcome.send(deletion)
            }

            return deletion
        } catch {
            state.notices.error.show(Self.deleteAdjustmentFailedMessage, for: error)
            return nil
        }
    }
}

private extension RecordsModel {
    static let deleteAdjustmentFailedMessage = "残高の調整を削除できませんでした"
}

public extension RecordsModel.AdjustmentRow {
    var id: Adjustment.ID {
        adjustment.id
    }
}

public extension RecordsModel.Output {
    func adjustmentRows(on date: LocalDate) -> [RecordsModel.AdjustmentRow] {
        guard
            showsAdjustments,
            let list = input.list.value
        else {
            return []
        }

        return list.adjustments
            .filter { $0.date == date }
            .sorted { $0.createdAt > $1.createdAt }
            .map { adjustment in
                RecordsModel.AdjustmentRow(
                    adjustment: adjustment,
                    walletName: list.wallets[adjustment.walletId]?.name ?? Self.walletFallback,
                    refundTitle: refundTitle(of: adjustment, in: list)
                )
            }
    }
}

extension RecordsModel.Output {
    func adjustedDays(besides days: [EntryDay]) -> [EntryDay] {
        guard
            showsAdjustments,
            let list = input.list.value
        else {
            return []
        }

        let recorded = Set(days.map(\.date))

        let dates = Set(list.adjustments.map(\.date))
            .filter { period.contains($0) && !recorded.contains($0) }

        return dates.map { EntryDay(date: $0, entries: []) }
    }
}

private extension RecordsModel.Output {
    static let walletFallback = "口座"

    var showsAdjustments: Bool {
        state.fields.filter.isEmpty && !state.fields.isSearching
    }

    func refundTitle(
        of adjustment: Adjustment,
        in list: EntryList
    ) -> String? {
        list.entries
            .first { $0.refundAdjustmentId == adjustment.id }
            .map { EntryRowItem($0, in: list).title }
    }
}
