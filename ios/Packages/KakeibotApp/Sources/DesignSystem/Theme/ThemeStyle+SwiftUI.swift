import Core
import SwiftUI

public extension ThemeStyle {
    var bodyFont: Font {
        .themed(.body, in: textFont, scale: textSize.scale)
    }
}

public extension ThemeCorner {
    func radius(_ base: CGFloat) -> CGFloat {
        (base * scale).rounded()
    }
}

public extension EnvironmentValues {
    @Entry var themeStyle = ThemeStyle.standard
}
