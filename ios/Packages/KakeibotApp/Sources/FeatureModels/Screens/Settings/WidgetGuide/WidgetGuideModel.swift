import Observation

@MainActor
@Observable
public final class WidgetGuideModel {
    public let state: State

    public init(
        place: WidgetGuidePlace = .home,
        sample: WidgetGuideSample = WidgetGuideSample(widget: .quickRecord, size: .medium)
    ) {
        self.state = State(place: place, sample: sample)
    }
}

public extension WidgetGuideModel {
    func show(_ sample: WidgetGuideSample?) {
        state.show(sample)
    }

    func showChosenSample() {
        state.showChosenSample()
    }
}
