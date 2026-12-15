import Core
import DesignSystem
import SwiftUI

struct ContactTextCard<Accessory: View>: View {
    @Binding var text: String

    let placeholder: String
    let height: CGFloat
    let isOverLimit: Bool
    let focus: FocusState<Bool>.Binding

    @ViewBuilder let accessory: () -> Accessory

    var body: some View {
        SettingsFormCard(spacing: Spacing.s) {
            ZStack(alignment: .topLeading) {
                if text.isEmpty {
                    Text(placeholder)
                        .textFont(.subheadline)
                        .foregroundStyle(Palette.hint)
                        .padding(.top, Spacing.s)
                        .padding(.leading, Spacing.xs)
                        .allowsHitTesting(false)
                }

                TextEditor(text: $text)
                    .textFont(.subheadline)
                    .foregroundStyle(Palette.text)
                    .tint(Palette.accent)
                    .scrollContentBackground(.hidden)
                    .focused(focus)
            }
            .frame(height: height)

            HStack(spacing: Spacing.s) {
                accessory()

                Spacer(minLength: 0)

                Text("\(text.count) / \(ContactMessage.maxLength)")
                    .textFont(.caption2)
                    .monospacedDigit()
                    .foregroundStyle(isOverLimit ? Palette.negative : Palette.hint)
            }
        }
    }
}

extension ContactTextCard where Accessory == EmptyView {
    init(
        text: Binding<String>,
        placeholder: String,
        height: CGFloat,
        isOverLimit: Bool,
        focus: FocusState<Bool>.Binding
    ) {
        self.init(
            text: text,
            placeholder: placeholder,
            height: height,
            isOverLimit: isOverLimit,
            focus: focus
        ) {
            EmptyView()
        }
    }
}
