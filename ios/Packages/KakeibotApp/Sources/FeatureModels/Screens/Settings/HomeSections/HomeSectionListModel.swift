import Core
import Observation
import Store

@MainActor
@Observable
public final class HomeSectionListModel {
    public let state: State
    public let input = Input()

    let dependencies: Dependencies

    public init(parts: ScreenParts) {
        self.state = State(wait: parts.wait)
        self.dependencies = Dependencies(database: parts.database)
    }
}

extension HomeSectionListModel {
    struct Dependencies {
        let database: AppDatabase
    }
}

public extension HomeSectionListModel {
    func load() async {
        do {
            let order = try await dependencies.database.setting(.homeSections)
            let hidden = try await dependencies.database.setting(.homeHiddenSections)
            let layout = HomeLayout(order: order, hidden: hidden)

            state.fields.layout = layout
            input.saved = .loaded(layout)
        } catch {
            state.notices.error.show(SettingMessage.loadFailed)
            input.saved = .failed
        }
    }

    func move(
        _ section: HomeSection,
        toSlot index: Int
    ) {
        state.fields.layout.move(section, toSlot: index)
    }

    func startDragging(_ section: HomeSection) {
        guard state.presented.dragging == nil else {
            return
        }

        let start = state.fields.layout.slots.firstIndex(of: .section(section)) ?? 0

        state.presented.dragging = Dragging(section: section, start: start)
    }

    func moveDragging(bySlots steps: Int) {
        guard let dragging = state.presented.dragging else {
            return
        }

        move(dragging.section, toSlot: dragging.start + steps)
    }

    @discardableResult
    func finishDragging() -> Bool {
        guard state.presented.dragging != nil else {
            return false
        }

        state.presented.dragging = nil

        return true
    }

    func save() async {
        let layout = state.fields.layout

        do {
            try await dependencies.database.setSetting(.homeSections, to: layout.order)
            try await dependencies.database.setSetting(.homeHiddenSections, to: layout.hidden)
            input.saved = .loaded(layout)
        } catch {
            state.notices.error.show(SettingMessage.saveFailed, for: error)
        }
    }
}

extension HomeSectionListModel: SettingsFoldModel {
    public func foldStore() -> SettingsFoldStore {
        SettingsFoldStore(dependencies.database)
    }
}
