import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntrySheet {
    var header: some View {
        HStack(spacing: Spacing.s) {
            EntryTypeSwitch(selection: typeBinding)

            Spacer(minLength: 0)

            if model.output.isEditing {
                RingButton(
                    systemImage: "trash",
                    style: .destructive,
                    label: "削除"
                ) {
                    model.perform {
                        await $0.delete()
                    }
                }
            }

            RingButton(systemImage: "xmark") {
                close()
            }
        }
    }
}

private extension EntrySheet {
    var typeBinding: Binding<Entry.Kind> {
        Binding(
            get: {
                model.state.fields.type
            },
            set: { type in
                var transaction = Transaction()

                transaction.disablesAnimations = true

                withTransaction(transaction) {
                    model.select(type)
                    model.resetDeck()
                    model.showSelectedCategory()
                }
            }
        )
    }
}
