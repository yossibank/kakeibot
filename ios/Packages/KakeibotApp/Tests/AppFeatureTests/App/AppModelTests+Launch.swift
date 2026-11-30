@testable import AppFeature
import Store
import Testing

extension AppModelTests {
    @Test
    func detectsForegroundAfterInactive() {
        let model = AppModel(openDatabase: AppDatabase.inMemory)

        let results = [
            model.receiveScene(.inactive),
            model.receiveScene(.active),
            model.receiveScene(.background),
            model.receiveScene(.inactive),
            model.receiveScene(.active),
            model.receiveScene(.active)
        ]

        #expect(results == [false, false, false, false, true, false])
    }

    @Test
    func revealsContentWhenCurtainLeaves() {
        let model = AppModel(openDatabase: AppDatabase.inMemory)
        let covering = model.state.reveal.curtain

        model.leaveCurtain()
        let leaving = model.state.reveal.curtain
        model.finishCurtain()
        model.leaveCurtain()

        #expect(covering.isShown && !covering.isRevealed)
        #expect(leaving.isShown && leaving.isRevealed)
        #expect(model.state.reveal.curtain == .finished)
        #expect(!model.state.reveal.curtain.isShown && model.state.reveal.curtain.isRevealed)
    }

    @Test
    func remembersSweepAndHomeLoad() {
        let model = AppModel(openDatabase: AppDatabase.inMemory)
        let before = [model.state.reveal.hasSwept, model.state.reveal.isHomeLoaded]

        model.finishSweep()
        model.markHomeLoaded()

        #expect(before == [false, false])
        #expect(model.state.reveal.hasSwept)
        #expect(model.state.reveal.isHomeLoaded)
    }
}
