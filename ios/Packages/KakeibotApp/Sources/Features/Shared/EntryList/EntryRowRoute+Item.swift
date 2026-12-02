import DesignSystem
import FeatureModels

extension EntryRow.Route {
    init(_ route: EntryRowItem.Route) {
        self.init(
            source: route.source,
            destination: route.destination
        )
    }
}
