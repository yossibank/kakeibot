import SwiftUI

public struct DisclosureMark: View {
    private let style: Style

    public init(_ style: Style = .row) {
        self.style = style
    }

    public var body: some View {
        switch style {
        case .row:
            image
                .sansFont(.footnote)
                .foregroundStyle(Palette.hint)

        case .link:
            image
                .sansFont(.caption2, weight: .semibold)

        case .strongLink:
            image
                .sansFont(.caption2, weight: .bold)

        case .band:
            image
                .sansFont(.footnote, weight: .bold)
        }
    }
}

public extension DisclosureMark {
    enum Style {
        case row
        case link
        case strongLink
        case band
    }
}

private extension DisclosureMark {
    var image: Image {
        Image(systemName: "chevron.right")
    }
}

#Preview {
    VStack(spacing: Spacing.l) {
        DisclosureMark()
        DisclosureMark(.link)
        DisclosureMark(.strongLink)
        DisclosureMark(.band)
    }
    .foregroundStyle(Palette.accent)
    .padding()
    .background(Palette.background)
}
