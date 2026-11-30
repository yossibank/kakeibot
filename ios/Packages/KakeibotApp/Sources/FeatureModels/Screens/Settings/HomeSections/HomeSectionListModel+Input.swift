import Core
import Observation
import Store

public extension HomeSectionListModel {
    @MainActor
    @Observable
    final class Input {
        public internal(set) var saved: Loadable<HomeLayout> = .loading

        public let hint = SettingsFoldInput.hint(.homeSections)
    }
}
