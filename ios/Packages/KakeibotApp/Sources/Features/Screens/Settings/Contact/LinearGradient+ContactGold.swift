import DesignSystem
import SwiftUI

extension LinearGradient {
    static var contactGold: LinearGradient {
        LinearGradient(
            colors: [Palette.goldFace, Palette.goldShade],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}
