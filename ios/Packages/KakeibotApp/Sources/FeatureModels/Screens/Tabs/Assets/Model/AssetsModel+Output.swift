import Core
import Store

public extension AssetsModel {
    struct UpcomingBill: Equatable, Sendable {
        public let bill: CardBill
        public let title: String
        public let icon: Icon?
        public let source: String?
        public let movedIn: [EntryRowItem]
        public let movedOut: [EntryRowItem]
    }

    @MainActor
    final class Output {
        let input: Input
        let state: State

        init(
            input: Input,
            state: State
        ) {
            self.input = input
            self.state = state
        }
    }

    struct Plan: Equatable, Identifiable, Sendable {
        public let id: Entry.ID
        public let date: LocalDate
        public let title: String
        public let wallet: String?
        public let change: Int
    }

    struct OutlookItem: Equatable, Identifiable, Sendable {
        public let source: Source
        public let date: LocalDate
        public let title: String
        public let wallet: String?
        public let change: Int
        public let balance: Int
    }

    struct Outlook: Equatable, Sendable {
        public let end: LocalDate
        public let start: Int
        public let items: [OutlookItem]
        public let later: [Plan]
    }

    struct MonthTotal: Equatable, Sendable {
        public let month: YearMonth
        public let total: Int
        public let netWorth: Int
    }
}

public extension AssetsModel.Output {
    var today: LocalDate {
        input.summary.input.today
    }

    var list: EntryList? {
        input.summary.input.list
    }

    var monthStartDay: MonthStartDay {
        input.summary.input.monthStartDay
    }

    var holdings: Holdings {
        input.summary.holdings
    }

    var outlook: AssetsModel.Outlook {
        input.summary.outlook
    }

    var changeFromLastMonth: Int {
        input.summary.changeFromLastMonth
    }

    var rows: [AssetsModel.WalletRow] {
        input.summary.rows
    }

    var sections: [AssetsModel.WalletSection] {
        input.summary.sections
    }

    var ownedSections: [AssetsModel.WalletSection] {
        sections.owned
    }

    var owedSections: [AssetsModel.WalletSection] {
        sections.owed
    }

    var upcomingBills: [AssetsModel.UpcomingBill] {
        input.summary.upcomingBills
    }

    var pendingRefunds: [EntryRowItem] {
        input.summary.pendingRefunds
    }

    var pendingRefundTotal: Int {
        pendingRefunds.reduce(0) { $0 + ($1.refund?.amount ?? 0) }
    }

    var billPages: [BillPage] {
        input.summary.billPages
    }

    var monthTotals: [AssetsModel.MonthTotal] {
        input.summary.monthTotals
    }

    var trendIndex: Int? {
        monthTotals.firstIndex { $0.month == state.fields.trendMonth }
    }

    var plans: [AssetsModel.Plan] {
        input.summary.plans
    }

    var currentMonth: YearMonth {
        today.periodMonth(startingOn: monthStartDay)
    }

    var total: Int {
        holdings.available
    }

    var showsNetWorth: Bool {
        input.summary.wallets.contains { [.investment, .loan].contains($0.kind.role) }
    }

    var shownBillPage: BillPage? {
        BillPage.page(state.fields.billPage, in: billPages)
    }

    var shownUpcomingBills: [AssetsModel.UpcomingBill] {
        shownBillPage.map { upcomingBills(in: $0.month) } ?? []
    }

    var upcomingBillTotal: Int {
        shownBillPage?.total ?? 0
    }

    func upcomingBills(in month: YearMonth) -> [AssetsModel.UpcomingBill] {
        upcomingBills.filter { $0.bill.month == month }
    }
}

public extension AssetsModel.OutlookItem {
    var id: Source {
        source
    }

    var isRecurring: Bool {
        switch source {
        case .plan: false
        case .recurring: true
        }
    }
}

public extension AssetsModel.OutlookItem {
    enum Source: Hashable, Sendable {
        case plan(Entry.ID)
        case recurring(Recurring.ID, LocalDate)
    }
}

public extension AssetsModel.Outlook {
    var isShown: Bool {
        !items.isEmpty || !later.isEmpty
    }

    var total: Int {
        items.last?.balance ?? start
    }

    var incomes: [AssetsModel.OutlookItem] {
        items.filter { $0.change > 0 }
    }

    var recurringExpenses: [AssetsModel.OutlookItem] {
        items.filter { $0.change < 0 && $0.isRecurring }
    }

    var planExpenses: [AssetsModel.OutlookItem] {
        items.filter { $0.change < 0 && !$0.isRecurring }
    }

    var laterChange: Int {
        later.reduce(0) { $0 + $1.change }
    }

    var lowest: AssetsModel.OutlookItem? {
        guard let lowest = items.min(by: { $0.balance < $1.balance }) else {
            return nil
        }

        let isDip = lowest.balance < start && lowest.balance < total
        let isShort = lowest.balance < 0

        guard isDip || isShort else {
            return nil
        }

        return lowest
    }
}

extension AssetsModel.UpcomingBill: Identifiable {
    public var id: Recurring.ID {
        bill.recurring.id
    }
}

extension AssetsModel.MonthTotal: Identifiable {
    public var id: YearMonth {
        month
    }
}
