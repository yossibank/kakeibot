import DesignSystem
import SwiftUI

struct LoadFailedPlaceholder: View {
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: Spacing.s) {
            Text("読めませんでした")
                .textFont(.footnote)
                .foregroundStyle(Palette.subtext)

            Button("もう一度読み込む", action: onRetry)
                .textFont(.caption)
                .foregroundStyle(Palette.accent)
                .frame(minHeight: 44)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Spacing.l)
    }
}

public extension View {
    func loadFailed(
        _ isFailed: Bool,
        onRetry: @escaping () -> Void
    ) -> some View {
        overlay {
            if isFailed {
                LoadFailedPlaceholder(onRetry: onRetry)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background { Backdrop() }
            }
        }
    }
}
