import Core
import DesignSystem
import FeatureModels

extension LaunchScreen {
    static var tabItems: [FloatingTabBar<LaunchScreen>.Item] {
        tabs.map { screen in
            .init(screen.title, systemImage: screen.systemImage, value: screen)
        }
    }
}
