import Core
import Foundation
import Observation
import Store

@MainActor
@Observable
public final class OnboardingModel: ScreenPerforming {
    public let state: State
    public let input: Input
    public let output: Output

    let dependencies: ScreenParts

    public init(
        parts: ScreenParts,
        today: LocalDate,
        newsVersion: String
    ) {
        let state = State(
            monthStart: MonthStartDayModel(parts: parts, today: today),
            budget: BudgetListModel(parts: parts, today: today),
            setup: SetupModel(parts: parts, newsVersion: newsVersion),
            wait: parts.wait
        )

        self.state = state
        self.input = Input()
        self.output = Output(state: state)
        self.dependencies = parts
    }
}

public extension OnboardingModel {
    func load() async {
        await state.submodels.monthStart.load()
        await state.submodels.budget.load()

        do {
            try await dependencies.database.insertTemplatesIfEmpty(at: dependencies.clock.now)
            input.weekStart = try await dependencies.database.setting(.weekStart)
        } catch {
            state.notices.error.show(Self.loadFailedMessage)
        }
    }

    func chooseWeekStart(_ weekStart: Weekday) async {
        input.weekStart = weekStart

        do {
            try await dependencies.database.setSetting(.weekStart, to: weekStart)
        } catch {
            state.notices.error.show(Self.saveFailedMessage, for: error)
        }
    }

    func choose(_ route: Route) {
        state.fields.route = route
    }

    func canTurn(forward: Bool) -> Bool {
        neighbor(forward: forward) != nil
    }

    func next() {
        guard let next = neighbor(forward: true) else {
            return
        }

        state.presented.page = next
    }

    func refreshPage() async {
        if state.presented.page == .budget {
            await state.submodels.budget.load()
        }
    }

    func back() {
        guard let previous = neighbor(forward: false) else {
            return
        }

        state.presented.page = previous
    }

    @discardableResult
    func finish() async -> Bool {
        let version = state.submodels.setup.input.newsVersion

        do {
            let seen = try await dependencies.database.setting(.whatsNewSeenVersion)

            if AppVersion.isNewer(version, than: seen) {
                try await dependencies.database.setSetting(.whatsNewSeenVersion, to: version)
            }

            try await dependencies.database.setSetting(.onboardingCompleted, to: true)
            state.outcome.send(())

            return true
        } catch {
            state.notices.error.show(Self.saveFailedMessage, for: error)
            return false
        }
    }

    func open(_ item: SetupItem) {
        state.fields.path.append(item)
    }
}

private extension OnboardingModel {
    static let loadFailedMessage = "設定を読めませんでした"
    static let saveFailedMessage = "設定を保存できませんでした"

    func neighbor(forward: Bool) -> Page? {
        let pages = output.pages

        guard let index = pages.firstIndex(of: state.presented.page) else {
            return nil
        }

        let offset = forward ? 1 : -1
        let target = index + offset

        return pages.indices.contains(target) ? pages[target] : nil
    }
}
