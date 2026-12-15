import DesignSystem
import SwiftUI

struct ContactStepTitle: View {
    let number: Int
    let title: String
    let note: String?

    init(
        _ number: Int,
        _ title: String,
        note: String? = nil
    ) {
        self.number = number
        self.title = title
        self.note = note
    }

    var body: some View {
        HStack(spacing: Spacing.s) {
            Text("\(number)")
                .sansFont(.caption2, weight: .bold)
                .foregroundStyle(Palette.accent)
                .frame(width: 20, height: 20)
                .overlay {
                    Circle()
                        .strokeBorder(Palette.accent, lineWidth: 1)
                }

            Text(title)
                .textFont(.subheadline, weight: .bold)
                .foregroundStyle(Palette.text)

            Spacer(minLength: Spacing.s)

            if let note {
                Text(note)
                    .textFont(.caption2)
                    .foregroundStyle(Palette.hint)
            }
        }
        .padding(.horizontal, Spacing.xxs)
    }
}
