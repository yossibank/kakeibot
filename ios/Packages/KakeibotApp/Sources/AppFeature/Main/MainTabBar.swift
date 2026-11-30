import DesignSystem
import FeatureModels
import SwiftUI

struct MainTabBar: View {
    let model: MainModel
    let hasSidebar: Bool
    let isAddHinted: Bool
    let onAdd: () -> Void

    var body: some View {
        if hasSidebar {
            SideTabBar(
                selection: selection,
                title: "かけいぼっと",
                items: MainView.tabItems,
                isAddHinted: isAddHinted,
                onAdd: onAdd
            )
        } else {
            FloatingTabBar(
                selection: selection,
                items: MainView.tabItems,
                isAddHinted: isAddHinted,
                onAdd: onAdd
            )
        }
    }
}

private extension MainTabBar {
    var selection: Binding<MainModel.Tab> {
        Binding {
            model.state.tabs.current
        } set: { tab in
            model.select(tab)
        }
    }
}
