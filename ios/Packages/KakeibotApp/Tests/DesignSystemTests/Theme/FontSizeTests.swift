import DesignSystem
import SwiftUI
import Testing

struct FontSizeTests {
    @Test
    func keepsSmallTextAtTheMinimum() {
        let small = Font.points(FontSize.caption2.rawValue, scale: 0.9, shared: 1)
        let standard = Font.points(FontSize.caption2.rawValue, scale: 1, shared: 1)
        #expect([small, standard] == [10, 11])
    }

    @Test
    func scalesTextAboveTheMinimum() {
        #expect(Font.points(FontSize.caption2.rawValue, scale: 1.15, shared: 1) == 11 * 1.15)

        #expect(Font.points(FontSize.callout.rawValue, scale: 0.9, shared: 1) == 16 * 0.9)
    }

    @Test
    func shrinksSharedTextBelowTheMinimum() {
        #expect(Font.points(FontSize.caption2.rawValue, scale: 0.9, shared: 0.8) == 8)
    }
}
