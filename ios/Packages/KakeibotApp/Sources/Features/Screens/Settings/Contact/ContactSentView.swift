import DesignSystem
import SwiftUI

struct ContactSentView: View {
    let title: String
    let note: String
    let onClose: () -> Void

    var body: some View {
        VStack(spacing: Spacing.l) {
            Spacer()

            Image(systemName: "checkmark")
                .font(.system(size: 28, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: 68, height: 68)
                .background(LinearGradient.contactGold, in: Circle())

            Text(title)
                .displayFont(.title2)
                .tracking(4)
                .foregroundStyle(Palette.text)

            Text(note)
                .textFont(.subheadline)
                .foregroundStyle(Palette.subtext)
                .multilineTextAlignment(.center)
                .lineSpacing(Spacing.xs)
                .fixedSize(horizontal: false, vertical: true)

            Spacer()

            PrimaryButton("閉じる", action: onClose)
        }
        .padding(.horizontal, Spacing.l)
        .padding(.bottom, Spacing.s)
    }
}
