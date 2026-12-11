import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension RecordsView {
    func selectionBar(_ selection: Set<Entry.ID>) -> some View {
        let type = model.output.batchType(of: selection)

        return ViewThatFits(in: .horizontal) {
            barContent(
                selection,
                type: type,
                isCompact: false,
                isStacked: false
            )

            barContent(
                selection,
                type: type,
                isCompact: false,
                isStacked: true
            )

            barContent(
                selection,
                type: type,
                isCompact: true,
                isStacked: true
            )
        }
        .padding(.horizontal, Spacing.s)
        .frame(minHeight: 56)
        .background(Palette.field, in: .capsule)
        .overlay {
            Capsule()
                .stroke(Palette.outline, lineWidth: 1)
        }
        .padding(.horizontal, Spacing.l)
        .padding(.bottom, Spacing.m)
    }
}

private extension RecordsView {
    func barContent(
        _ selection: Set<Entry.ID>,
        type: Entry.Kind?,
        isCompact: Bool,
        isStacked: Bool
    ) -> some View {
        HStack(spacing: Spacing.xs) {
            selectAll(selection, isCompact: isCompact)

            Spacer(minLength: 4)

            barButtons(
                selection,
                type: type,
                isStacked: isStacked
            )
        }
    }

    func selectAll(
        _ selection: Set<Entry.ID>,
        isCompact: Bool
    ) -> some View {
        let selectsAll = model.output.selectsAllShown(selection)
        let title = selectsAll ? "すべて外す" : "すべて選ぶ"
        let systemImage = selectsAll ? "xmark" : "checkmark"

        return HStack(spacing: Spacing.s) {
            Text("\(selection.count) 件")
                .textFont(.subheadline, weight: .semibold)
                .monospacedDigit()
                .foregroundStyle(Palette.accentStrong)
                .lineLimit(1)
                .fixedSize()

            ChipButton(isSelected: selectsAll) {
                model.select(selectsAll ? [] : model.output.selectingAllShown(in: selection))
            } content: {
                HStack(spacing: Spacing.xs) {
                    Image(systemName: systemImage)

                    if !isCompact {
                        Text(title)
                    }
                }
                .lineLimit(1)
            }
            .fixedSize()
            .disabled(model.output.shownEntryIDs.isEmpty)
        }
        .padding(.leading, Spacing.s)
        .animation(.snappy, value: selectsAll)
    }

    func barButtons(
        _ selection: Set<Entry.ID>,
        type: Entry.Kind?,
        isStacked: Bool
    ) -> some View {
        HStack(spacing: Spacing.xs) {
            barButton(
                "カテゴリ",
                systemImage: "tag",
                block: model.output.batchCategoryBlock(of: selection),
                isStacked: isStacked
            ) {
                if let type {
                    model.present(.batch(.category(type)))
                }
            }

            barButton(
                "口座",
                systemImage: "building.columns",
                block: model.output.batchWalletBlock(of: selection),
                isStacked: isStacked
            ) {
                model.present(.batch(.wallet))
            }

            barButton(
                "削除",
                systemImage: "trash",
                block: model.output.batchDeleteBlock(of: selection),
                isStacked: isStacked,
                tint: Palette.negative
            ) {
                model.requestDelete(Array(selection)) { ids in
                    onDeleteEntries(ids)
                    finishSelecting()
                }
            }
        }
    }

    func barButton(
        _ title: String,
        systemImage: String,
        block: String?,
        isStacked: Bool,
        tint: Color = Palette.accent,
        action: @escaping () -> Void
    ) -> some View {
        let opacity = block == nil ? 1 : 0.4

        return Button {
            if let block {
                model.state.notices.error.inform(block)
            } else {
                action()
            }
        } label: {
            Group {
                if isStacked {
                    VStack(spacing: Spacing.xxs) {
                        Image(systemName: systemImage)
                            .sansFont(.body, weight: .semibold)

                        Text(title)
                            .textFont(size: .caption)
                    }
                    .frame(minWidth: 44)
                } else {
                    Label(title, systemImage: systemImage)
                        .textFont(.subheadline, weight: .medium)
                }
            }
            .lineLimit(1)
            .fixedSize()
            .foregroundStyle(tint)
            .padding(.horizontal, Spacing.s)
            .frame(minHeight: 44)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
        .opacity(opacity)
    }
}
