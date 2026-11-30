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
        if state.presented.shownSample != sample {
            state.presented.shownSample = sample
        }

        if let sample,
           state.fields.sample != sample {
            state.fields.sample = sample
        }
    }

    func showChosenSample() {
        show(state.fields.sample)
    }
}
