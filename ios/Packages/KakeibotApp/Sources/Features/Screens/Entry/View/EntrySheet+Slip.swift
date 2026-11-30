import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntrySheet {
    var showsRecent: Bool {
        isBlankEntry && (deck == .category || deck == .transfer)
    }

    var summary: some View {
        EntrySlip(
            model: model,
            deck: deck,
            today: today,
            isMemoActive: model.state.presented.screen.isEditingMemo,
            listening: voice.state.presented.step == .listening ? voice : nil,
            preview: voice.input.preview,
            growth: layout.slipGrowth,
            onSelect: { next in
                show(next)
            },
            onMemo: {
                editMemo(true)
            },
            onOpenItems: {
                open(.items)
            },
            onReceipt: quickReceipt,
            onVoice: quickVoice
        )
    }
}

private extension EntrySheet {
    var isBlankEntry: Bool {
        !model.output.isEditing && model.output.amount <= 0
    }

    var quickReceipt: (() -> Void)? {
        guard
            showsReceiptButton,
            !voice.output.isActive
        else {
            return nil
        }

        return startReceipt
    }

    var quickVoice: (() -> Void)? {
        guard
            showsVoiceButton,
            !voice.output.isActive
        else {
            return nil
        }

        return startVoice
    }

    func startReceipt() {
        withAnimation(.snappy) {
            receipt.start(for: model, isPro: isPro)
        }
    }
}
