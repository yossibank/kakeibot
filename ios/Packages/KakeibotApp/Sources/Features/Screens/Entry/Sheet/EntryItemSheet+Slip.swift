import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntryItemSheet {
    var bottomBar: some View {
        PrimaryButton("＋ 品目を追加") {
            startAdding()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
    }

    var slip: some View {
        VStack(spacing: 0) {
            dock

            Group {
                if items.output.isNaming {
                    keyboardCall
                } else {
                    keypad
                }
            }
            .padding(.horizontal, 16)
            .frame(height: padHeight, alignment: .top)
            .background(Palette.paper)
        }
    }

    func startAdding() {
        focus = nil

        withAnimation(.snappy) {
            items.startAdding(in: model)
        } completion: {
            items.scrollToLive()
        }
    }

    func edit(_ index: Int) {
        focus = nil

        withAnimation(.snappy) {
            items.edit(index, in: model)
        } completion: {
            items.scrollToLive()
        }
    }

    func remove(_ index: Int) {
        guard !items.output.isStriking else {
            return
        }

        guard !(isInputting && draft.isEditing(index)) else {
            withAnimation(.snappy) {
                items.remove(index, from: model)
            }

            return
        }

        withAnimation(.easeOut(duration: Self.strikeDuration)) {
            items.strike(index, in: model)
        } completion: {
            withAnimation(.snappy) {
                items.remove(index, from: model)
            }
        }
    }

    func restore() {
        withAnimation(.snappy) {
            items.restoreLast(in: model)
        }
    }

    func leaveInput() {
        focus = nil

        guard isInputting else {
            return
        }

        withAnimation(.snappy) {
            items.close()
        }
    }

    func showName() {
        withAnimation(.snappy) {
            items.showName()
        }
    }

    func showAmount() {
        withAnimation(.snappy) {
            items.showAmount()
        }
    }

    func choose(_ suggestion: String) {
        withAnimation(.snappy) {
            items.choose(suggestion)
        }
    }

    func submit() {
        guard items.output.canSubmit else {
            return
        }

        let isEditing = draft.editing != nil

        withAnimation(.snappy) {
            items.submit(in: model)

            if isEditing {
                items.close()
            }
        }
    }
}
