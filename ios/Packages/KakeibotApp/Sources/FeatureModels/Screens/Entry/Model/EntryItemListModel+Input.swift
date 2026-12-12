import Core
import Observation

public extension EntryItemListModel {
    @MainActor
    @Observable
    final class Input {
        public internal(set) var recentNames: [String] = []
        public internal(set) var frequentNames: [String] = []
        public internal(set) var receiptSavedCount = 0
        public internal(set) var receiptGuideHidden = false
        public internal(set) var swipeShown = false

        var readings: [String: String] = [:]
        var taxRates: [String: EntryItem.TaxRate?] = [:]
    }
}
