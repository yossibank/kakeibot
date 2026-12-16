import Core
import DesignSystem
import FeatureModels
import Features
import SwiftUI

extension MainView {
    var homeTab: some View {
        MainTabLayer(state: model.state, value: .home) {
            HomeView(
                model: home,
                setup: setup,
                appIcon: appIcon,
                isSheetOpen: model.state.presented.sheet.current != nil,
                onAction: handle
            )
            .tabScreen(home, round: model.state.round)
            .tabContent()
        }
    }

    var recordsTab: some View {
        MainTabLayer(state: model.state, value: .records) {
            RecordsView(
                model: records,
                onOpenEntry: openEntry,
                onAddEntry: model.addEntry(on:),
                onOpenRecurring: openRecurring,
                onChangeEntries: { ids, change in
                    notice.perform {
                        await $0.changeEntries(ids, to: change)
                    }
                },
                onDeleteEntries: { ids in
                    notice.perform {
                        await $0.deleteEntries(ids)
                    }
                },
                onDeleteAdjustment: model.receive
            )
            .tabScreen(records, round: model.state.round)
            .tabContent()
        }
    }

    var reviewTab: some View {
        MainTabLayer(state: model.state, value: .review) {
            ReviewView(
                model: review,
                onOpenEntry: openEntry,
                onOpenRecurring: openRecurring,
                onOpenDay: showDay,
                onAddEntry: model.addEntry(on:),
                onOpenRecurrings: openRecurrings
            )
            .tabScreen(review, round: model.state.round)
            .tabContent()
        }
    }

    var assetsTab: some View {
        MainTabLayer(state: model.state, value: .assets) {
            AssetsView(
                model: assets,
                onTransfer: model.addTransfer,
                onOpenWallet: { id in
                    model.state.presented.sheet.show(.wallet(id))
                },
                onOpenRecurring: openRecurring,
                onOpenEntry: openEntry,
                onMarkReward: {
                    model.state.presented.sheet.show(.reward)
                }
            )
            .tabScreen(assets, round: model.state.round)
            .tabContent()
        }
    }
}

private extension MainView {
    func handle(_ action: HomeAction) {
        switch action {
        case .openSettings: model.state.presented.sheet.show(.settings)
        case .openNews: openNews()
        case let .openSetup(item): model.state.presented.sheet.show(.setup(item))
        case let .openEntry(id): openEntry(id)
        case let .addEntry(date): model.addEntry(on: date)
        case let .deleteEntry(id): deleteEntry(id)
        case .showRecords: showRecords()
        case .showReview: model.select(.review)
        case .showAssets: model.select(.assets)
        case let .openDay(date): showDay(date)
        case .openRecurrings: openRecurrings()
        case let .openRecurring(id): openRecurring(id)
        case let .useTemplate(template): useTemplate(template)
        case .addTemplate: model.state.presented.sheet.show(.newTemplate)
        case let .openOrderMenu(frame): openOrderMenu(at: frame)
        case .retry: retry()
        }
    }

    func deleteEntry(_ id: Entry.ID) {
        notice.perform {
            await $0.delete(id, in: home.input.list.value)
        }
    }

    func showRecords() {
        records.openCurrentMonth()
        model.select(.records)
    }

    func openOrderMenu(at frame: CGRect) {
        withAnimation(Motion.quick) {
            layout.orderMenuAnchor = frame
        }
    }
}
