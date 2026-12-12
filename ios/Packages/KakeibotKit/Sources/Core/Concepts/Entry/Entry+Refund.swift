public extension Entry {
    var ownAmount: Int {
        amount - refundAmount
    }

    var pendingRefund: Int {
        refundDate == nil ? refundAmount : 0
    }

    var refundAdjustmentId: Adjustment.ID {
        Adjustment.ID(id.uuid)
    }
}
