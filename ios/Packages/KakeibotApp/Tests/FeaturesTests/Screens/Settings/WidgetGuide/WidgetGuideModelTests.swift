import FeatureModels
import Testing

@MainActor
struct WidgetGuideModelTests {
    @Test
    func startsFromQuickRecordOnHome() {
        let model = WidgetGuideModel()

        #expect(model.state.presented.place == .home)
        #expect(model.state.fields.sample == WidgetGuideSample(widget: .quickRecord, size: .medium))
        #expect(model.state.presented.shownSample == nil)
    }

    @Test
    func showsSampleOfEveryWidget() {
        let widgets = Set(WidgetGuideSample.all.map(\.widget))

        #expect(widgets == Set(WidgetGuideWidget.allCases))
    }

    @Test
    func choosesSampleShownInCarousel() {
        let model = WidgetGuideModel()
        let budget = WidgetGuideSample(widget: .budget, size: .small)

        model.showChosenSample()
        let aligned = model.state.presented.shownSample

        model.show(budget)

        #expect(aligned == WidgetGuideSample(widget: .quickRecord, size: .medium))
        #expect(model.state.presented.shownSample == budget)
        #expect(model.state.fields.sample == budget)
    }

    @Test
    func keepsChosenSampleWhileCarouselIsAway() {
        let budget = WidgetGuideSample(widget: .budget, size: .medium)
        let model = WidgetGuideModel(place: .lockScreen, sample: budget)

        model.show(nil)
        model.state.presented.place = .home
        model.showChosenSample()

        #expect(model.state.fields.sample == budget)
        #expect(model.state.presented.shownSample == budget)
    }
}
