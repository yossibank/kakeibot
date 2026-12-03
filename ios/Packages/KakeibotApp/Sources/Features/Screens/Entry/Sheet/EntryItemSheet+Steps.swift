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
                .overlay {
                    Capsule()
                        .strokeBorder(Palette.outline, lineWidth: 1)
                }
                .contentShape(.capsule)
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
