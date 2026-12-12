import Core
import StoreKit

enum WidgetPro {
    static func isUnlocked() async -> Bool {
        for await result in Transaction.currentEntitlements {
            if case let .verified(transaction) = result,
               transaction.productID == ProProduct.id,
               transaction.revocationDate == nil {
                return true
            }
        }

        return false
    }
}
