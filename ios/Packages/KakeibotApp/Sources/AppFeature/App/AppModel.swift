import CloudKit
import Core
import DesignSystem
import FeatureModels
import Features
import Foundation
import Notifications
import Observation
import OSLog
import Store
import SwiftUI
import Sync
import WidgetKit

@MainActor
@Observable
final class AppModel: ScreenPerforming {
    let state: State
    let input: Input
    let dependencies: Dependencies
    let runtime = Runtime()

    init(
        openDatabase: @escaping @Sendable () throws -> AppDatabase,
        scheduler: NotificationScheduler = NotificationScheduler(),
        router: NotificationRouter = .shared,
        shareInbox: SyncShareInbox = .shared,
        proStore: ProStore = .live,
        retryDelays: [Duration] = ScreenObservation.retryDelays,
        clock: ScreenClock = .system,
        wait: ScreenWait = .system,
        currentDay: (@Sendable () -> LocalDate)? = nil
    ) {
        let currentDay = currentDay ?? {
            clock.today
        }

        self.state = State(wait: wait)
        self.input = Input(today: currentDay())

        self.dependencies = Dependencies(
            openDatabase: openDatabase,
            clock: clock,
            currentDay: currentDay,
            scheduler: scheduler,
            router: router,
            shareInbox: shareInbox,
            proStore: proStore,
            retryDelays: retryDelays
        )
    }
}

extension AppModel {
    @MainActor
    final class Runtime {
        var syncEngine: SyncEngine?
        var sharedSyncEngine: SyncEngine?
        var widgetReload: Task<Void, Never>?
    }

    struct Dependencies {
        let openDatabase: @Sendable () throws -> AppDatabase
        let clock: ScreenClock
        let currentDay: @Sendable () -> LocalDate
        let scheduler: NotificationScheduler
        let router: NotificationRouter
        let shareInbox: SyncShareInbox
        let proStore: ProStore
        let retryDelays: [Duration]
    }
}

extension AppModel {
    static let widgetReloadDelay: Duration = .seconds(1)

    var hasDatabase: Bool {
        state.launch.database != nil
    }

    var route: PlannedNotification.Route? {
        dependencies.router.route
    }

    var receivedShareCount: Int {
        dependencies.shareInbox.receivedCount
    }

    static func live() -> AppModel {
        AppModel(openDatabase: AppDatabase.appGroup)
    }

    func screenProStore() -> ProStore {
        dependencies.proStore
    }

    func open() async {
        guard case .opening = state.launch else {
            return
        }

        let openDatabase = dependencies.openDatabase

        do {
            let database = try await Task.detached {
                try openDatabase()
            }.value

            await generateRecurring(in: database)

            let completed = try await database.setting(.onboardingCompleted)

            input.look = await (try? database.themeLook()) ?? .followsDevice
            input.style = await (try? database.style()) ?? .standard

            let parts = ScreenParts(database: database, clock: dependencies.clock)
            let opened = Opened(database: database, parts: parts)

            setLaunch(completed ? .ready(opened) : .onboarding(opened))
        } catch {
            setLaunch(.failed)
        }
    }

    func retryOpen() async {
        guard case .failed = state.launch else {
            return
        }

        setLaunch(.opening)
        await open()
    }

    func open(_ url: URL) {
        dependencies.router.open(url)
    }

    func finishRoute() {
        dependencies.router.finish()
    }

    func finishOnboarding() {
        guard case let .onboarding(opened) = state.launch else {
            return
        }

        setLaunch(.ready(opened))
    }

    func changeScene(to phase: ScenePhase) {
        switch phase {
        case .background: AppDatabase.suspend()
        default: AppDatabase.resume()
        }

        if receiveScene(ForegroundReturn.Phase(phase)) {
            returnToForeground()
        }
    }

    func refreshDay() async {
        input.today = dependencies.currentDay()

        guard let database = state.launch.database else {
            return
        }

        _ = try? await database.reloadAfterOtherProcesses()
        await generateRecurring(in: database)
        await scheduleNotifications(in: database)
    }

    func observeSync() async {
        guard let database = state.launch.database else {
            return
        }

        await watch(database.syncActivityUpdates()) { activity in
            self.input.syncActivity = activity
        }
    }

    func observationID<Base: Hashable>(_ base: Base) -> ObservationID<Base> {
        ObservationID(base: base, round: state.observation.count)
    }

    func returnToForeground() {
        restartStoppedObservation()
    }

    @discardableResult
    func watch<Values: AsyncSequence>(
        _ values: @autoclosure () -> Values,
        receive: nonisolated(nonsending) (Values.Element) async -> Void
    ) async -> Bool {
        let isFailed = await ScreenObservation.retry(
            values(),
            retryDelays: dependencies.retryDelays,
            receive: receive
        )

        if isFailed {
            markObservationStopped()
        }

        return isFailed
    }

    func observePro() async {
        guard let database = state.launch.database else {
            return
        }

        let status = await dependencies.proStore.status()

        await apply(status, in: database)

        if !status.isUnlocked {
            let store = dependencies.proStore

            Task {
                _ = try? await store.price()
            }
        }

        for await status in dependencies.proStore.updates() {
            await apply(status, in: database)
        }
    }

    func setLaunch(_ launch: AppModel.Launch) {
        state.launch = launch
    }

    func receiveScene(_ phase: ForegroundReturn.Phase) -> Bool {
        state.foreground.receive(phase)
    }

    func markObservationStopped() {
        state.stop.stop()
    }

    func restartStoppedObservation() {
        guard state.stop.resume() else {
            return
        }

        state.observation.restart()
    }
}

private extension AppModel {
    static let recurringFailedMessage = "固定費を自動で記録できませんでした"
    static let stopSyncFailedMessage = "同期を止められませんでした。設定の「同期と共有」から止めてください"

    func generateRecurring(in database: AppDatabase) async {
        do {
            try await database.generateRecurringEntries(
                through: input.today,
                at: dependencies.clock.now
            )
        } catch {
            guard !AppDatabase.isInterrupted(error) else {
                return
            }

            state.notices.error.show(Self.recurringFailedMessage, for: error)
        }
    }

    func apply(
        _ status: ProStatus,
        in database: AppDatabase
    ) async {
        if input.isPro != status.isUnlocked {
            input.isPro = status.isUnlocked
            reloadWidgets()
        }

        guard status == .revoked else {
            return
        }

        do {
            guard try await database.isSyncEnabled() else {
                return
            }

            try await database.turnOffSync()
        } catch {
            state.notices.error.show(Self.stopSyncFailedMessage)
        }
    }
}
