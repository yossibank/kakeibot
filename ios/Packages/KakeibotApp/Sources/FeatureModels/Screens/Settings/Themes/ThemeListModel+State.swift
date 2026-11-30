import Core
import Observation
import Store

public extension ThemeListModel {
    enum Offer: Hashable, Sendable {
        case create(base: ThemePalette?)
        case select(ThemeChoice)
    }

    enum EditTarget: Hashable, Identifiable, Sendable {
        case new(base: ThemePalette?)
        case edit(Theme)
    }

    enum Overlay: Hashable, Sendable {
        case menu(ThemeChoice)
        case editing(EditTarget)
        case offer(Offer)
    }

    struct Presented: ScreenEditable {
        public var overlay = Shown<Overlay>()

        public internal(set) var suggestedIcon: AppIconChoice?
        public internal(set) var pressing: ThemeChoice?
    }

    @MainActor
    struct Notices: ScreenNotices {
        public let error: ErrorNotice
        public let deletion: UndoNotice<Deletion>

        init(wait: ScreenWait) {
            self.error = ErrorNotice(wait: wait)
            self.deletion = UndoNotice(wait: wait)
        }
    }

    @MainActor
    @Observable
    final class State: NoticesHolding {
        public var presented = Presented()

        public let notices: Notices

        init(wait: ScreenWait) {
            self.notices = Notices(wait: wait)
        }
    }
}

public extension ThemeListModel.Overlay {
    var menu: ThemeChoice? {
        guard case let .menu(choice) = self else {
            return nil
        }

        return choice
    }

    var editing: ThemeListModel.EditTarget? {
        guard case let .editing(target) = self else {
            return nil
        }

        return target
    }

    var offer: ThemeListModel.Offer? {
        guard case let .offer(offer) = self else {
            return nil
        }

        return offer
    }
}

public extension ThemeListModel.EditTarget {
    var id: String {
        switch self {
        case .new: "new"
        case let .edit(theme): theme.id.description
        }
    }

    var theme: Theme? {
        switch self {
        case .new: nil
        case let .edit(theme): theme
        }
    }

    var base: ThemePalette? {
        switch self {
        case let .new(base): base
        case .edit: nil
        }
    }
}

public extension ThemeListModel.Offer {
    var feature: String {
        switch self {
        case .create: "テーマを作るの"
        case .select: "作ったテーマ"
        }
    }
}

public extension ThemeListModel.State {
    var menu: ThemeChoice? {
        presented.overlay.current?.menu
    }

    var editing: ThemeListModel.EditTarget? {
        presented.overlay.current?.editing
    }

    var offer: ThemeListModel.Offer? {
        presented.overlay.current?.offer
    }
}

extension ThemeListModel.State {
    func press(_ choice: ThemeChoice?) {
        if presented.pressing != choice {
            presented.pressing = choice
        }
    }

    func present(_ overlay: ThemeListModel.Overlay) {
        if presented.overlay.current != overlay {
            presented.overlay.show(overlay)
        }
    }

    func close(_ overlay: ThemeListModel.Overlay?) {
        if let overlay,
           presented.overlay.current == overlay {
            presented.overlay.closeAll()
        }
    }
}
