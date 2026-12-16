import Core
import DesignSystem
import SwiftUI

extension FeedbackTopic {
    var tint: Color {
        switch self {
        case .wish: Palette.caution
        case .trouble: Palette.saturday
        case .praise: Palette.negative
        case .other: Palette.subtext
        }
    }
}
