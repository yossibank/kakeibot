import Core
import SwiftUI

public enum TemplateCardSize: Sendable {
    case regular
    case large
}

public extension TemplateCardSize {
    var textSpacing: CGFloat {
        switch self {
        case .regular: 4
        case .large: 8
        }
    }

    var height: CGFloat {
        switch self {
        case .regular: 116
        case .large: 172
        }
    }

    func nameFont(in style: ThemeStyle) -> Font {
        let size: FontSize = self == .regular ? .callout : .title3
        return display(size, weight: .medium, in: style)
    }

    func amountFont(in style: ThemeStyle) -> Font {
        let size: FontSize = self == .regular ? .title3 : .largeTitle
        return display(size, weight: .medium, in: style)
    }

    func emptyAmountFont(in style: ThemeStyle) -> Font {
        let size: FontSize = self == .regular ? .footnote : .callout
        return display(size, weight: .regular, in: style)
    }
}

extension TemplateCardSize {
    var nameLines: Int {
        switch self {
        case .regular: 2
        case .large: 1
        }
    }

    var nameScale: CGFloat {
        switch self {
        case .regular: 1
        case .large: 0.8
        }
    }

    var badge: TemplateBadge.Size {
        switch self {
        case .regular: .regular
        case .large: .large
        }
    }

    var gap: CGFloat {
        switch self {
        case .regular: 8
        case .large: 12
        }
    }

    var spacing: CGFloat {
        switch self {
        case .regular: 8
        case .large: 16
        }
    }

    var padding: CGFloat {
        switch self {
        case .regular: 12
        case .large: 24
        }
    }

    var amountHeight: CGFloat {
        switch self {
        case .regular: 26
        case .large: 42
        }
    }

    var cornerRadius: CGFloat {
        switch self {
        case .regular: Radius.xl
        case .large: Radius.xxl
        }
    }

    func detailFont(in style: ThemeStyle) -> Font {
        let font = style.textFont
        let scale = style.textSize.scale

        switch self {
        case .regular: return .themed(.caption2, in: font, scale: scale)
        case .large: return .themed(.caption, in: font, scale: scale)
        }
    }
}

private extension TemplateCardSize {
    func display(
        _ size: FontSize,
        weight: Font.Weight,
        in style: ThemeStyle
    ) -> Font {
        .themed(size, weight: weight, in: style.displayFont, scale: style.textSize.scale)
    }
}
