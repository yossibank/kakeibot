import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension WalletEditSheet {
    var previewName: String {
        model.state.fields.name.isEmpty ? "名前" : model.state.fields.name
    }

    var iconStrokeWidth: CGFloat {
        model.state.submodels.icon.isPresented ? 2 : IconBadge.lineWidth
    }

    var preview: some View {
        WalletRowCard(
            name: previewName,
            kind: model.state.fields.kind,
            amount: model.output.initialBalance,
            caption: "最初の残高"
        ) {
            Button {
                focus = nil
                model.state.submodels.icon.present()
            } label: {
                WalletRowBadge(
                    icon: model.state.submodels.icon.preview,
                    strokeWidth: iconStrokeWidth
                )
                .overlay(alignment: .bottomTrailing) {
                    EditBadge()
                        .offset(x: 8, y: 4)
                }
                .contentShape(.rect)
            }
            .buttonStyle(.plain)
        }
    }
}
