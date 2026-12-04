@testable import DesignSystem
import SwiftUI
import Testing

struct ViewKeyboardOverlapTests {
    @Test
    func measuresTheOverlapWithTheKeyboard() {
        let frame = CGRect(x: 0, y: 50, width: 375, height: 728)
        #expect(KeyboardOverlapReader.overlap(for: frame, keyboardTop: 467) == 311)
    }

    @Test
    func reportsNoOverlapWhenTheKeyboardIsHidden() {
        let frame = CGRect(x: 0, y: 50, width: 375, height: 728)
        #expect(KeyboardOverlapReader.overlap(for: frame, keyboardTop: 812) == 0)
    }
}
