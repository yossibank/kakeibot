@testable import FeatureModels
import Testing
import TestSupport

@MainActor
struct TimedNoticeTests {
    @Test
    func clearsAfterDuration() async {
        let clock = ManualWait()
        let notice = TimedNotice<Int>(wait: clock.wait, duration: .seconds(3))

        notice.show(2)
        await ObservationWait.until { clock.isSleeping }
        let shown = notice.isShowing(2)
        clock.advance(by: .seconds(3))
        await ObservationWait.until { notice.current == nil }

        #expect(shown)
        #expect(!notice.isShowing(2))
    }

    @Test
    func keepsLaterValueWhenEarlierTimeEnds() async {
        let clock = ManualWait()
        let notice = TimedNotice<Int>(wait: clock.wait, duration: .seconds(3))

        notice.show(1)
        await ObservationWait.until { clock.isSleeping }
        clock.advance(by: .seconds(2))
        notice.show(2)
        await ObservationWait.until { clock.deadlines == [.seconds(5)] }
        clock.advance(by: .seconds(1))
        let kept = notice.current
        clock.advance(by: .seconds(2))
        await ObservationWait.until { notice.current == nil }

        #expect(kept == 2)
    }

    @Test
    func clearsAtOnce() {
        let notice = TimedNotice<Int>(wait: ManualWait().wait, duration: .seconds(3))

        notice.show(1)
        notice.clear()

        #expect(notice.current == nil)
    }
}
