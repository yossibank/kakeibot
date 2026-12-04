import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntryItemSheet {
    var keyboardCall: some View {
        Button {
            refocus()
        } label: {
            Label("キーボードを出す", systemImage: "keyboard")
                .textFont(.subheadline, weight: .bold)
                .foregroundStyle(Palette.accentStrong)
                .padding(.horizontal, 24)
                .frame(minHeight: 48)
                .background(Palette.card, in: .rect(cornerRadius: corner.radius(12)))
                .overlay {
                    RoundedRectangle(cornerRadius: corner.radius(12))
                        .strokeBorder(Palette.accent.opacity(.medium), lineWidth: 1)
                }
                .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .padding(.top, 24)
    }

    func followStep() {
        if isInputting, items.output.isNaming {
            focus = .name
        } else if focus == .name {
            focus = nil
        }
    }

    func refocus() {
        guard items.output.isNaming else {
            return
        }

        focus = nil
        items.callKeyboard()
    }
}
