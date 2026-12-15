import DesignSystem
import SwiftUI

struct ContactEmailField: View {
    @Binding var text: String

    let prompt: String
    let isInvalid: Bool
    let focus: FocusState<Bool>.Binding

    var body: some View {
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
        }
        .frame(minHeight: 24)
    }
}
