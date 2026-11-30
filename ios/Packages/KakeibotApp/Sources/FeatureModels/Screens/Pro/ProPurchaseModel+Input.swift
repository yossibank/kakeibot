import Foundation
import Observation
import OSLog

public extension ProPurchaseModel {
    @MainActor
    @Observable
    final class Input {
        public internal(set) var price: String?

        init(price: String?) {
            self.price = price
        }
    }
}
