import Core
import DesignSystem
import SwiftUI

struct ContactEmailField: View {
    @Binding var text: String

    @Environment(\.themeStyle.corner) private var corner

    let prompt: String
    let isInvalid: Bool
    let focus: FocusState<Bool>.Binding

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            HStack(spacing: Spacing.m) {
                Image(systemName: "envelope")
                    .sansFont(.callout, weight: .light)
                    .foregroundStyle(Palette.accent)

                TextField(prompt, text: $text, prompt: Text(prompt).foregroundStyle(Palette.hint))
                    .textFont(.subheadline)
                    .foregroundStyle(isInvalid ? Palette.negative : Palette.text)
                    .tint(Palette.accent)
                    .keyboardType(.emailAddress)
                    .textContentType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .submitLabel(.done)
                    .focused(focus)

                if isFilled {
                    Image(systemName: isInvalid
                        ? "exclamationmark.circle.fill"
                        : "checkmark.circle.fill")
                        .sansFont(.callout)
                        .foregroundStyle(isInvalid ? Palette.negative : Palette.accent)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .padding(.horizontal, Spacing.m)
            .frame(minHeight: 44)
            .background(Palette.cardTint, in: .rect(cornerRadius: corner.radius(Radius.m)))

            if isInvalid {
                Text("メールアドレスの形になっていません")
                    .textFont(.caption)
                    .foregroundStyle(Palette.negative)
                    .transition(.opacity)
            }
        }
        .animation(.snappy, value: isInvalid)
        .animation(.snappy, value: isFilled)
    }
}

private extension ContactEmailField {
    var isFilled: Bool {
        !text.trimmingCharacters(in: .whitespaces).isEmpty
    }
}
