import SwiftUI

public struct MenuHeader<Leading: View>: View {
    let title: String
    let leading: Leading

    public init(
        _ title: String,
        @ViewBuilder leading: () -> Leading
    ) {
        self.title = title
        self.leading = leading()
    }

    public var body: some View {
        HStack(spacing: Spacing.m) {
            leading
                .foregroundStyle(Palette.accent)

            Text(title)
                .displayFont(.footnote)
                .tracking(1)
                .foregroundStyle(Palette.accentStrong)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Spacer(minLength: 0)
        }
        .padding(.horizontal, Spacing.l)
        .frame(height: 44)
    }
}
