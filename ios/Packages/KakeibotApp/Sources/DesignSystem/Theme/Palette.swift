import Core
import SwiftUI

public enum Palette {
    public static let backgroundTop = Color(themed: \.backgroundTop)
    public static let backgroundBottom = Color(themed: \.backgroundBottom)
    public static let panel = Color(themed: \.panel)
    public static let cardTop = Color(themed: \.cardTop)
    public static let cardBottom = Color(themed: \.cardBottom)
    public static let line = Color(themed: \.line)
    public static let accent = Color(themed: \.accent)
    public static let accentDeep = Color(themed: \.accentDeep)
    public static let accentStrong = Color(themed: \.accentStrong)
    public static let text = Color(themed: \.text)
    public static let subtext = Color(themed: \.subtext)
    public static let hint = Color(themed: \.hint)
    public static let negative = Color(semantic: .rose)
    public static let increase = Color(semantic: .rose, rose: 0xC2410C)
    public static let caution = Color(semantic: .amber)
    public static let holiday = Color(semantic: .holiday)
    public static let saturday = Color(semantic: .saturday)
    public static let shadow = Color(rgb: 0x000000, lightOpacity: 0.18)
    public static let softShadow = Color(rgb: 0x000000, lightOpacity: 0.09)
    public static let scrim = Color(rgb: 0x000000, lightOpacity: 0.4)
    public static let glow = Color(themed: \.accent, lightOpacity: 0.4)
    public static let lit = Color(themed: \.accent, lightOpacity: 0.5)
    public static let tile = Color(themed: \.panel, lightOpacity: 0)
    public static let paper = Color(paperOf: \.paper)
    public static let paperEdge = Color(paperOf: \.paperEdge)
    public static let hairline = accent.opacity(.subtle)
    public static let outline = accent.opacity(.medium)
    public static let faint = lit.opacity(.faint)
    public static let proInk = Color(rgb: 0x1F1A14)
    public static let proMark = Color(rgb: 0xE6C27A)
    public static let freshAmber = Color(rgb: 0xF59E0B)
    public static let freshOrange = Color(rgb: 0xEA580C)
    public static let freshPink = Color(rgb: 0xDB2777)

    public static let field = Color(
        light: \.cardTop,
        dark: \.panel
    )

    public static let cardTint = Color(
        light: { ThemePalette.mix($0.accent, ($0.cardTop, 0.94)) },
        dark: { ThemePalette.mix($0.accent, ($0.cardTop, 0.84)) }
    )

    public static let goldLight = Color(
        light: { ThemePalette.mix($0.accent, (0xFFFFFF, 0.4)) },
        dark: \.accentStrong
    )

    public static let goldFace = Color(
        light: { ThemePalette.mix($0.accent, (0xFFFFFF, 0.15)) },
        dark: \.accent
    )

    public static let goldShade = Color(
        light: \.accent,
        dark: \.accentDeep
    )

    public static let sticker = Color(
        light: { _ in 0xFFD84A },
        dark: { _ in 0xE6C04A }
    )

    public static let stickerInk = Color(
        light: { _ in 0x3A2E05 },
        dark: { _ in 0x2A2104 }
    )

    public static var background: LinearGradient {
        LinearGradient(
            colors: [backgroundTop, backgroundBottom],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    public static var card: LinearGradient {
        LinearGradient(
            colors: [cardTop, cardBottom],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    public static var gold: LinearGradient {
        LinearGradient(
            colors: [goldFace, goldShade],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    public static var proGold: LinearGradient {
        LinearGradient(
            colors: [
                Color(rgb: 0xF5DE9E),
                Color(rgb: 0xCC9E52),
                Color(rgb: 0xFAE6AD)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    public static var proNight: LinearGradient {
        LinearGradient(
            colors: [Color(rgb: 0x29241F), Color(rgb: 0x0D0D0D)],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    public static func signed(
        _ amount: Int,
        otherwise color: Color = accentStrong
    ) -> Color {
        amount < 0 ? negative : color
    }

    public static func background(of palette: ThemePalette) -> LinearGradient {
        LinearGradient(
            colors: [
                Color(rgb: palette.backgroundTop),
                Color(rgb: palette.backgroundBottom)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}

public extension EnvironmentValues {
    var palette: ThemePalette {
        get {
            self[PaletteKey.self]
        }
        set {
            self[PaletteKey.self] = newValue
        }
    }
}
