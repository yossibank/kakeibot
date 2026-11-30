import Observation

public extension WidgetGuideModel {
    struct Fields: ScreenEditable {
        public internal(set) var sample: WidgetGuideSample
    }

    struct Presented: ScreenEditable {
        public var place: WidgetGuidePlace

        public internal(set) var shownSample: WidgetGuideSample?
    }

    @MainActor
    @Observable
    final class State {
        public var fields: Fields
        public var presented: Presented

        init(
            place: WidgetGuidePlace,
            sample: WidgetGuideSample
        ) {
            self.fields = Fields(sample: sample)
            self.presented = Presented(place: place)
        }
    }
}
