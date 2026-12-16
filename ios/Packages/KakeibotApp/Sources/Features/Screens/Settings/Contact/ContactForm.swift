import DesignSystem
import SwiftUI

struct ContactForm<Content: View>: View {
    let isRunning: Bool
    let canSend: Bool
    let hint: String?
    let isEditing: Bool
    let onEndEditing: () -> Void
    let onSend: () -> Void

    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: Spacing.m) {
            ScrollView {
                VStack(alignment: .leading, spacing: SettingsSpacing.section) {
                    content()
                }
                .padding(.vertical, Spacing.s)
                .background {
                    Color.clear
                        .contentShape(.rect)
                        .onTapGesture(perform: onEndEditing)
                }
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)

            VStack(spacing: Spacing.s) {
                if let hint {
                    Text(hint)
                        .textFont(.caption)
                        .foregroundStyle(Palette.subtext)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .transition(.opacity)
                }

                PrimaryButton(isRunning ? "送信中…" : "送信する", action: onSend)
                    .disabled(!canSend)
            }
            .padding(.bottom, isEditing ? Spacing.m : 0)
        }
        .animation(.snappy, value: hint)
        .animation(.snappy, value: isEditing)
    }
}
