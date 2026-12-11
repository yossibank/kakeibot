import Core
import SwiftUI

public enum FontSize: CGFloat, Sendable {
    case caption2 = 11
    case caption = 12
    case footnote = 13
    case subheadline = 15
    case callout = 16
    case body = 17
    case title3 = 20
    case title2 = 22
    case title = 28
    case largeTitle = 32
    case display = 40
}

public extension FontSize {
    static let minimumPoints: CGFloat = 10
}

public extension Font {
    static func themed(
        _ size: FontSize,
        weight: Weight? = nil,
        in font: ThemeFont,
        scale: Double,
        shared: Double = 1
    ) -> Font {
        let points = points(size.rawValue, scale: scale, shared: shared)
        let design: Design = font == .mincho ? .serif : .default

        let base: Font = font.customName.map { name in
            .custom(name, fixedSize: points)
        } ?? .system(size: points, design: design)

        guard let weight else {
            return base
        }

        return base.weight(weight)
    }

    static func display(
        size: CGFloat,
        weight: Weight = .regular,
        in font: ThemeFont
    ) -> Font {
        if let name = font.customName {
            return .custom(name, fixedSize: size)
        }

        let design: Design = font == .mincho ? .serif : .default

        return .system(size: size, weight: weight, design: design)
    }

    static func sans(
        _ size: FontSize,
        weight: Weight = .regular,
        scale: Double,
        shared: Double = 1
    ) -> Font {
        let points = points(size.rawValue, scale: scale, shared: shared)
        return .system(size: points, weight: weight)
    }

    static func points(
        _ base: CGFloat,
        scale: Double,
        shared: Double
    ) -> CGFloat {
        max(base * scale, FontSize.minimumPoints) * shared
    }
}

private extension ThemeFont {
    var customName: String? {
        switch self {
        case .mincho, .gothic: nil
        case .rounded: "HiraMaruProN-W4"
        case .dot: "DotGothic16-Regular"
        case .pop: "HachiMaruPop-Regular"
        case .handwriting, .textbook, .boldMincho, .boldGothic, .kanaMincho: downloadName
        }
    }
}
