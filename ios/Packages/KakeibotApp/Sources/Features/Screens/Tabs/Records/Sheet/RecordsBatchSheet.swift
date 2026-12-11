import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct RecordsBatchSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.themeStyle.corner) private var corner

    let model: RecordsModel
    let target: RecordsModel.BatchTarget
    let count: Int
    let onChoose: (EntryBatchChange) -> Void

    var body: some View {
        FittedSheet {
            VStack(spacing: Spacing.xl) {
                header

                VStack(spacing: Spacing.s) {
                    switch target {
                    case let .category(type):
                        ForEach(model.output.batchCategories(for: type)) { category in
                            row(
                                category.name,
                                icon: model.output.icon(for: category),
                                change: .category(category.id)
                            )
                        }

                    case .wallet:
                        ForEach(model.output.batchWallets) { wallet in
                            row(
                                wallet.name,
                                icon: model.output.icon(for: wallet),
                                change: .wallet(wallet.id)
                            )
                        }
                    }
                }
                .sharesTextScale(id: names)
            }
        }
    }
}

private extension RecordsBatchSheet {
    var header: some View {
        SheetHeader {
            dismiss()
        } title: {
            SheetTitle(title)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
    }

    func row(
        _ name: String,
        icon: Icon?,
        change: EntryBatchChange
    ) -> some View {
        Button {
            onChoose(change)
            dismiss()
        } label: {
            HStack(spacing: Spacing.m) {
                IconBadge(icon, size: 36)

                Text(name)
                    .textFont(.subheadline)
                    .foregroundStyle(Palette.text)
                    .sharedTextScale()

                Spacer(minLength: 8)
            }
            .padding(.horizontal, Spacing.l)
            .frame(minHeight: 56)
            .background(Palette.panel, in: shape)
            .overlay {
                shape
                    .stroke(Palette.line, lineWidth: 1)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

private extension RecordsBatchSheet {
    var shape: RoundedRectangle {
        RoundedRectangle(cornerRadius: corner.radius(Radius.l))
    }

    var names: [String] {
        switch target {
        case let .category(type): model.output.batchCategories(for: type).map(\.name)
        case .wallet: model.output.batchWallets.map(\.name)
        }
    }

    var title: String {
        switch target {
        case .category: "\(count) 件のカテゴリを変える"
        case .wallet: "\(count) 件の口座を変える"
        }
    }
}
