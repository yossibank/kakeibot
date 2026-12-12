import DesignSystem
import FeatureModels

extension EntryRow {
    init(_ item: EntryRowItem) {
        self.init(
            icon: item.icon,
            title: item.title,
            tag: item.tag,
            detail: item.detail,
            route: item.route.map(EntryRow.Route.init),
            amount: item.amount,
            type: item.type,
            isRecurring: item.isRecurring,
            refund: item.refund.map { refund in
                EntryRow.Refund(
                    text: refund.text,
                    isPending: refund.isPending,
                    paidAmount: item.paidAmount
                )
            }
        )
    }
}
