import Core
import Foundation
import Observation
import Store

public extension StampEditModel {
    @MainActor
    struct Notices: ScreenNotices {
        public let error: ErrorNotice

        init(wait: ScreenWait) {
            self.error = ErrorNotice(wait: wait)
        }
    }

    @MainActor
    struct Submodels {
        public let icon = SettingsIconEditorModel(glyph: .star)
    }

    @MainActor
    @Observable
    final class State: NoticesHolding {
        public let notices: Notices
        public let submodels = Submodels()

        init(wait: ScreenWait) {
            self.notices = Notices(wait: wait)
        }
    }
}
