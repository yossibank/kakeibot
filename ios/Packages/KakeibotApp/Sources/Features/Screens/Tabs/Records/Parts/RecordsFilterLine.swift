import DesignSystem
import SwiftUI

struct RecordsFilterLine: View {
    let title: String
    let onOpen: () -> Void
    let onClear: () -> Void

    var body: some View {
        HStack(spacing: Spacing.s) {
            Image(systemName: "line.3.horizontal.decrease")
                .sansFont(.caption2, weight: .semibold)
                .foregroundStyle(Palette.accent)

            Text(title)
                .textFont(.caption)
                .foregroundStyle(Palette.text)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Spacer()

            Button(action: onClear) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(Palette.hint)
                    .frame(width: 32, height: 32)
                    .tapArea(6)
            }
            .buttonStyle(.plain)
        }
        .padding(.leading, Spacing.m)
        .background(Palette.lit.opacity(.subtle), in: Capsule())
        .contentShape(.rect)
        .onTapGesture(perform: onOpen)
        .transition(.opacity)
    }
}
