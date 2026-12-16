import Core
import DesignSystem
import SwiftUI

extension SupportTopic {
    var tint: Color {
        switch self {
        case .saving: Palette.negative
        case .sync: Palette.saturday
        case .widget: Palette.accent
        case .amount: Palette.caution
        case .usage: Palette.accentStrong
        case .other: Palette.subtext
        }
    }
}
