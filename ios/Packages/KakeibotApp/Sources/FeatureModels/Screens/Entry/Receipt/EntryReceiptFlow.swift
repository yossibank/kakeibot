import Core
import CoreGraphics
import Observation

@MainActor
@Observable
public final class EntryReceiptFlow: ScreenPerforming {
    public let state: State
    public let output: Output

    let dependencies: Dependencies

    public convenience init() {
        self.init(
            read: EntryReceiptReader.read,
            itemsDelay: Self.coverDismissDelay
        )
    }

    init(
        read: @escaping ([CGImage]) async -> ReceiptReading,
        prepare: @escaping @MainActor () -> Void = EntryReceiptReader.prepare,
        itemsDelay: Duration = .zero
    ) {
        let state = State()

        self.state = state
        self.output = Output(state: state)

        self.dependencies = Dependencies(
            read: read,
            prepare: prepare,
            itemsDelay: itemsDelay
        )
    }
}

extension EntryReceiptFlow {
    struct Dependencies {
        let read: ([CGImage]) async -> ReceiptReading
        let prepare: @MainActor () -> Void
        let itemsDelay: Duration
    }
}

public extension EntryReceiptFlow {
    internal static let coverDismissDelay: Duration = .milliseconds(400)
    internal static let offerFeature = "4 回目からのレシートの読み取り"
    internal static let unreadMessage = "レシートを読めませんでした。明るい所で撮り直してください"
    internal static let totalMessage = "レシートの合計を読みました"

    func start(
        for model: EntryModel,
        isPro: Bool
    ) {
        guard model.output.items.canReadReceipt(isPro: isPro) else {
            showOffer(Self.offerFeature)
            return
        }

        dependencies.prepare()
        open(showsGuide: model.output.items.showsReceiptGuide)
    }

    func confirmGuide() {
        dependencies.prepare()
        openCamera()
    }

    func cancel() {
        close()
    }

    func saveGuideChoice(for model: EntryModel) async {
        guard state.fields.hidesGuide else {
            return
        }

        await model.state.submodels.items.hideReceiptGuide()
    }

    @discardableResult
    func scan(
        _ pages: [CGImage],
        into model: EntryModel
    ) async -> Outcome {
        startReading()

        let reading = await dependencies.read(pages)

        close()

        guard !reading.isEmpty else {
            model.state.notices.error.show(Self.unreadMessage)
            return .unread
        }

        let hasAmount = await model.apply(reading)

        if reading.items.isEmpty, hasAmount {
            model.state.notices.error.inform(Self.totalMessage)
        }

        let outcome = Outcome.read(itemCount: reading.items.count, hasAmount: hasAmount)

        if !reading.items.isEmpty {
            try? await Task.sleep(for: dependencies.itemsDelay)
        }

        state.outcome.send(outcome)

        return outcome
    }

    func closeOffer() {
        state.presented.offer.closeAll()
    }
}

extension EntryReceiptFlow {
    func showOffer(_ feature: String) {
        state.presented.offer.show(feature)
    }

    func open(showsGuide: Bool) {
        state.presented.offer.closeAll()
        state.fields.hidesGuide = false
        state.presented.step = showsGuide ? .guide : .camera
    }

    func openCamera() {
        state.presented.step = .camera
    }

    func startReading() {
        state.presented.step = .reading
    }

    func close() {
        state.presented.step = nil
    }
}
