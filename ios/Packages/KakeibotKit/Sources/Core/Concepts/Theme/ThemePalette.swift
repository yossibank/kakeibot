import Foundation

public struct ThemePalette: Hashable, Sendable {
    public var backgroundTop: UInt32
    public var backgroundBottom: UInt32
    public var panel: UInt32
    public var cardTop: UInt32
    public var cardBottom: UInt32
    public var line: UInt32
    public var accent: UInt32
    public var accentDeep: UInt32
    public var accentStrong: UInt32
    public var text: UInt32
    public var subtext: UInt32
    public var hint: UInt32

    public init(
        backgroundTop: UInt32,
        backgroundBottom: UInt32,
        panel: UInt32,
        cardTop: UInt32,
        cardBottom: UInt32,
        line: UInt32,
        accent: UInt32,
        accentDeep: UInt32,
        accentStrong: UInt32,
        text: UInt32,
        subtext: UInt32,
        hint: UInt32
    ) {
        self.backgroundTop = backgroundTop
        self.backgroundBottom = backgroundBottom
        self.panel = panel
        self.cardTop = cardTop
        self.cardBottom = cardBottom
        self.line = line
        self.accent = accent
        self.accentDeep = accentDeep
        self.accentStrong = accentStrong
        self.text = text
        self.subtext = subtext
        self.hint = hint
    }
}

public extension ThemePalette {
    enum Role: String, CaseIterable, Codable, Sendable {
        case backgroundTop
        case backgroundBottom
        case panel
        case cardTop
        case cardBottom
        case line
        case accent
        case accentDeep
        case accentStrong
        case text
        case subtext
        case hint
    }
}

private extension ThemePalette {
    struct Mixes: Sendable {
        let backgroundBottom: (UInt32, Double)
        let panel: (UInt32, Double)
        let cardBottom: (UInt32?, Double)
        let accentDeep: (UInt32, Double)
        let accentStrong: (UInt32, Double)
    }
}

public extension ThemePalette {
    static let night = ThemePalette(
        backgroundTop: 0x16223D,
        backgroundBottom: 0x080C16,
        panel: 0x0E1628,
        cardTop: 0x141C2F,
        cardBottom: 0x090D18,
        line: 0x26314A,
        accent: 0xCDAA6B,
        accentDeep: 0x8F6C38,
        accentStrong: 0xF4E6C1,
        text: 0xEDE6D6,
        subtext: 0x8C97AE,
        hint: 0x7F8AA1
    )

    var unreadableRoles: [Role] {
        Self.readableRoles.compactMap { role, minimum in
            let lowest = Self.surfaces.map { Self.contrast(self[role], self[$0]) }.min() ?? 0
            return lowest < minimum ? role : nil
        }
    }

    var isLight: Bool {
        let onBlack = Self.contrast(backgroundTop, 0x000000)
        let onWhite = Self.contrast(backgroundTop, 0xFFFFFF)
        return onBlack > onWhite
    }

    init(
        background: UInt32,
        surface: UInt32,
        text: UInt32,
        subtext: UInt32,
        accent: UInt32
    ) {
        let onBlack = Self.contrast(background, 0x000000)
        let onWhite = Self.contrast(background, 0xFFFFFF)
        let mixes = onBlack > onWhite ? Mixes.light : Mixes.dark
        let (cardTarget, cardRatio) = mixes.cardBottom
        let cardBottomMix = (cardTarget ?? background, cardRatio)
        let backgroundBottom = Self.mix(background, mixes.backgroundBottom)
        let panel = Self.mix(background, mixes.panel)
        let cardBottom = Self.mix(surface, cardBottomMix)
        let line = Self.mix(surface, (text, 0.12))
        let accentDeep = Self.mix(accent, mixes.accentDeep)
        let accentStrong = Self.mix(accent, mixes.accentStrong)
        let hint = Self.mix(subtext, (background, 0.12))

        self.init(
            backgroundTop: background,
            backgroundBottom: backgroundBottom,
            panel: panel,
            cardTop: surface,
            cardBottom: cardBottom,
            line: line,
            accent: accent,
            accentDeep: accentDeep,
            accentStrong: accentStrong,
            text: text,
            subtext: subtext,
            hint: hint
        )
    }

    static func contrast(
        _ first: UInt32,
        _ second: UInt32
    ) -> Double {
        let firstLuminance = luminance(first)
        let secondLuminance = luminance(second)
        let lighter = max(firstLuminance, secondLuminance)
        let darker = min(firstLuminance, secondLuminance)
        return (lighter + 0.05) / (darker + 0.05)
    }

    static func mix(
        _ color: UInt32,
        _ target: (UInt32, Double)
    ) -> UInt32 {
        let (other, ratio) = target

        let channels = [UInt32(16), 8, 0].map { shift in
            let from = Double((color >> shift) & 0xFF)
            let to = Double((other >> shift) & 0xFF)
            let mixed = (from + (to - from) * ratio).rounded()
            return UInt32(mixed) << shift
        }

        return channels.reduce(0, |)
    }

    subscript(role: Role) -> UInt32 {
        switch role {
        case .backgroundTop: backgroundTop
        case .backgroundBottom: backgroundBottom
        case .panel: panel
        case .cardTop: cardTop
        case .cardBottom: cardBottom
        case .line: line
        case .accent: accent
        case .accentDeep: accentDeep
        case .accentStrong: accentStrong
        case .text: text
        case .subtext: subtext
        case .hint: hint
        }
    }
}

extension ThemePalette {
    static let surfaces: [Role] = [
        .backgroundTop,
        .backgroundBottom,
        .panel,
        .cardTop,
        .cardBottom
    ]
}

private extension ThemePalette {
    static let luminanceWeights = [0.2126, 0.7152, 0.0722]

    static let readableRoles: [(Role, Double)] = [
        (.accent, 3),
        (.accentStrong, 4.5),
        (.text, 4.5),
        (.subtext, 3),
        (.hint, 3)
    ]

    static func luminance(_ rgb: UInt32) -> Double {
        let channels = [rgb >> 16, rgb >> 8, rgb].map { value in
            let ratio = Double(value & 0xFF) / 255
            let linear = (ratio + 0.055) / 1.055
            return ratio <= 0.04045 ? ratio / 12.92 : pow(linear, 2.4)
        }

        return zip(channels, Self.luminanceWeights).map { $0 * $1 }.reduce(0, +)
    }
}

private extension ThemePalette.Mixes {
    static let dark = Self(
        backgroundBottom: (0x000000, 0.6),
        panel: (0x000000, 0.35),
        cardBottom: (0x000000, 0.55),
        accentDeep: (0x000000, 0.35),
        accentStrong: (0xFFFFFF, 0.6)
    )

    static let light = Self(
        backgroundBottom: (0x000000, 0.04),
        panel: (0x000000, 0.02),
        cardBottom: (nil, 0.5),
        accentDeep: (0xFFFFFF, 0.35),
        accentStrong: (0x000000, 0.45)
    )
}
