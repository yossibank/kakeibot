import DesignSystem
import SwiftUI

struct ContactProgressBar: View {
    let done: Int
    let total: Int

    var body: some View {
        HStack(spacing: Spacing.xs) {
            ForEach(0..<total, id: \.self) { index in
                Capsule()
                    .fill(index < done ? Palette.accent : Palette.accent.opacity(.subtle))
                    .frame(height: 4)
            }

            Text("\(done) / \(total)")
                .textFont(.caption2)
                .monospacedDigit()
                .foregroundStyle(Palette.subtext)
                .padding(.leading, Spacing.xs)
        }
        .animation(.snappy, value: done)
    }
}
