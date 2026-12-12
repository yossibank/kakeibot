import Core
import Foundation
import Observation

public extension EntryItemListModel {
    struct Receipt: Equatable {
        public internal(set) var list: [EntryItem.Draft] = []
        public internal(set) var taxIncluded = false

        var store: String?
        var isRead = false
    }

    struct RemovedItem: Hashable, Sendable {
        public let id = UUID()
        public let index: Int
        public let item: EntryItem.Draft
    }

    @MainActor
    struct Notices {
        let error: ErrorNotice
    }

    @MainActor
    @Observable
    final class State {
        public internal(set) var receipt = Receipt()

        let notices: Notices

        init(error: ErrorNotice) {
            self.notices = Notices(error: error)
        }
    }
}

public extension EntryItemListModel.Receipt {
    var totals: EntryItemTotal {
        EntryItemTotal(list, taxIncluded: taxIncluded)
    }

    var count: Int {
        list.reduce(0) { count, item in
            count + EntryItemListModel.pieceCount(amount: item.amount, quantity: item.quantity)
        }
    }

    var canAdjust: Bool {
        (0...AmountCalculator.maxValue).contains(totals.total)
    }

    func hasItem(at index: Int) -> Bool {
        list.indices.contains(index)
    }
}

extension EntryItemListModel.Receipt {
    mutating func forgetReadNames() {
        for index in list.indices {
            list[index].readName = nil
        }
    }
}

extension EntryItemListModel.Notices {
    func report(_ error: any Error) {
        guard !(error is CancellationError) else {
            return
        }

        self.error.show(EntryModel.message(for: error))
    }
}
