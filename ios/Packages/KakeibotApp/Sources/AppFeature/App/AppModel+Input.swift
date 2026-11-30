import Core
import Observation
import Store
import Sync

extension AppModel {
    @MainActor
    @Observable
    final class Input {
        var today: LocalDate
        var look: ThemeLook = .followsDevice
        var style: ThemeStyle = .standard
        var syncActivity = SyncActivity(isSyncEnabled: false, isSharing: false)
        var isPro = false

        init(today: LocalDate) {
            self.today = today
        }
    }
}
