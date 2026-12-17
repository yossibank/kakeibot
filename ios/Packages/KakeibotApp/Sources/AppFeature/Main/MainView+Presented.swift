import Core
import DesignSystem
import FeatureModels
import Features
import SwiftUI

extension MainView {
    var templateOrderBinding: Binding<TemplateOrder> {
        Binding {
            home.input.templateOrder
        } set: { order in
            home.perform {
                await $0.setTemplateOrder(order)
            }
        }
    }

    @ViewBuilder
    func sheetContent(for sheet: MainModel.Sheet) -> some View {
        switch sheet {
        case .new:
            EntrySheet(
                model: model.state.submodels.draft,
                startsReceipt: model.state.entry.startsReceipt,
                onChange: show,
                onContinue: records.markFresh
            )

        case let .edit(id):
            editEntrySheet(id)

        case .settings:
            SettingsMenuSheet(
                parts: parts,
                today: today,
                appIcon: appIcon
            )

        case let .template(template):
            templateEntrySheet(template)

        case .transfer:
            EntrySheet(
                model: model.state.submodels.draft,
                onChange: show,
                onContinue: records.markFresh
            )

        case .newTemplate:
            newTemplateSheet

        case let .recurring(id):
            recurringSheet(id)

        case let .setup(item):
            setupSheet(item)

        case .reward:
            RecordsRewardSheet(model: records, date: today)

        case let .whatsNew(seenVersion):
            WhatsNewSheet(seenVersion: seenVersion, onTry: tryFeature)

        case .periodRecurrings:
            periodRecurringsSheet

        case let .wallet(id):
            walletSheet(id)

        case .pro:
            NavigationStack {
                ProView(model: ProPurchaseModel(store: proStore))
            }
        }
    }

    func openEntry(_ id: Entry.ID) {
        model.state.presented.sheet.show(.edit(id))
    }

    func openRecurring(_ id: Recurring.ID) {
        model.state.presented.sheet.show(.recurring(id))
    }

    func openRecurrings() {
        model.state.presented.sheet.show(.periodRecurrings)
    }

    func showDay(_ date: LocalDate) {
        records.open(date)
        model.select(.records)
    }

    func open(_ route: PlannedNotification.Route) {
        onRouteOpened()

        model.perform {
            await $0.open(route)
        }
    }

    func openNews() {
        model.state.presented.sheet.show(.whatsNew(seenVersion: setup.output.seenNewsVersion))

        setup.perform {
            await $0.markNewsSeen()
        }
    }

    func tryFeature(_ action: WhatsNewRelease.Action) {
        let destination = Self.destination(of: action)

        model.perform {
            await $0.move(to: destination.tab, opening: destination.sheet)
        }
    }

    func useTemplate(_ template: EntryTemplate) {
        guard template.amount != nil else {
            model.state.presented.sheet.show(.template(template))
            return
        }

        home.perform {
            await $0.record(template)
        }
    }

    func show(_ change: EntryChange) {
        notice.show(change)
        records.markFresh(change)

        appReview.perform {
            await $0.ask(after: change)
        }
    }
}

private extension MainView {
    var newTemplateSheet: some View {
        TemplateEditSheet(
            model: TemplateEditModel(
                parts: parts,
                type: home.state.fields.templateType
            )
        )
    }

    var periodRecurringsSheet: some View {
        HomeRecurringSheet(
            model: home,
            onOpenRecurring: { id in
                model.state.presented.sheet.show(.recurring(id))
            }
        )
    }

    func editEntrySheet(_ id: Entry.ID) -> some View {
        EntrySheet(
            model: EntryModel(
                parts: parts,
                editing: id,
                date: today
            ),
            onChange: show,
            onContinue: records.markFresh
        )
    }

    func templateEntrySheet(_ template: EntryTemplate) -> some View {
        EntrySheet(
            model: EntryModel(
                parts: parts,
                date: today,
                template: template
            ),
            onChange: show,
            onContinue: records.markFresh
        )
    }

    func recurringSheet(_ id: Recurring.ID) -> some View {
        RecurringEditSheet(
            model: RecurringEditModel(
                parts: parts,
                today: today,
                editing: id
            )
        ) { deletion in
            model.receive(deletion)
        }
    }

    func setupSheet(_ item: SetupItem) -> some View {
        NavigationStack {
            SetupDestination(
                item,
                parts: parts,
                today: today,
                appIcon: appIcon,
                templateType: home.state.fields.templateType
            )
            .toolbar(.hidden, for: .navigationBar)
            .environment(\.isSettingsSheetRoot, true)
        }
    }

    func walletSheet(_ id: Wallet.ID) -> some View {
        WalletEditSheet(
            model: WalletEditModel(
                parts: parts,
                editing: id
            )
        ) { _ in } onDelete: { deletion in
            model.receive(deletion)
        }
    }
}
