import Core
import CoreGraphics
import Observation

public extension EntryReceiptFlow {
    enum Step: Hashable, Sendable {
        case guide
        case camera
        case reading
    }

    enum Outcome: Equatable {
        case unread
        case read(itemCount: Int, hasAmount: Bool)
    }

    struct Fields: ScreenEditable {
        public var hidesGuide = false
    }

    struct Presented: ScreenEditable {
        public var offer = Shown<String>()

        public internal(set) var step: Step?
    }

    @MainActor
    @Observable
    final class State {
        public var fields = Fields()
        public var presented = Presented()

        public internal(set) var outcome = ScreenOutcome<Outcome>()
    }
}

extension EntryReceiptFlow.State {
    func showOffer(_ feature: String) {
        presented.offer.show(feature)
    }

    func closeOffer() {
        presented.offer.closeAll()
    }

    func open(showsGuide: Bool) {
        presented.offer.closeAll()
        fields.hidesGuide = false
        presented.step = showsGuide ? .guide : .camera
    }

    func openCamera() {
        presented.step = .camera
    }

    func startReading() {
        presented.step = .reading
    }

    func close() {
        presented.step = nil
    }
}
