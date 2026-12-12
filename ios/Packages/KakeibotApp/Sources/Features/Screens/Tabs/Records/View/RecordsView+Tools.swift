import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension RecordsView {
    static let layoutOptions: [CapsulePicker<RecordsLayout>.Option] = [
        .init("カレンダー", value: .calendar),
        .init("一覧", value: .list)
    ]

    @ViewBuilder
    var filterLine: some View {
        if let title = model.output.filterTitle {
            RecordsFilterLine(title: title) {
                model.present(.filter)
            } onClear: {
                clearFilter()
            }
        }
    }

    var selectButton: some View {
        let isSelecting = selection != nil

        return toolButton(
            systemImage: isSelecting ? "checkmark" : "checkmark.circle",
            title: isSelecting ? "完了" : "選択",
            isOn: isSelecting
        ) {
            withAnimation(.snappy) {
                if isSelecting {
                    model.finishSelecting()
                } else {
                    model.select([])
                }
            }
        }
    }

    func header(_ slide: PageSlideProxy) -> some View {
        TabHeader("記録") {
            CapsulePicker(selection: layoutBinding(slide), options: Self.layoutOptions)
        }
    }

    func toolRow(_ slide: PageSlideProxy) -> some View {
        RecordsToolLayout(spacing: Spacing.s, minLeadingWidth: 200) {
            monthStepper(slide)

            HStack(spacing: Spacing.s) {
                if model.input.layout == .list {
                    selectButton
                }

                filterButton(title: "絞り込み")

                toolButton(systemImage: "magnifyingglass", title: "検索") {
                    openSearch()
                }
            }
        }
    }

    func filterButton(title: String?) -> some View {
        toolButton(
            systemImage: "line.3.horizontal.decrease",
            title: title,
            isOn: !model.state.fields.filter.isEmpty
        ) {
            model.present(.filter)
        }
    }

    func toolButton(
        systemImage: String,
        title: String? = nil,
        isOn: Bool = false,
        action: @escaping () -> Void
    ) -> some View {
        let fill = isOn ? Palette.lit.opacity(.subtle) : Color.clear
        let ring = isOn ? Palette.accent : Palette.line

        return Button(action: action) {
            VStack(spacing: Spacing.xxs) {
                Image(systemName: systemImage)
                    .sansFont(.footnote, weight: .semibold)
                    .foregroundStyle(Palette.accent)
                    .frame(width: 36, height: 36)
                    .background(fill, in: Circle())
                    .overlay {
                        Circle()
                            .stroke(ring, lineWidth: 1)
                    }

                if let title {
                    Text(title)
                        .textFont(.caption2)
                        .foregroundStyle(Palette.subtext)
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .fixedSize()
                }
            }
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    func layoutBinding(_ slide: PageSlideProxy) -> Binding<RecordsLayout> {
        Binding {
            model.input.layout
        } set: { layout in
            let layouts = RecordsLayout.allCases
            let from = layouts.firstIndex(of: model.input.layout) ?? 0
            let to = layouts.firstIndex(of: layout) ?? 0

            slide.run(forward: to > from) {
                model.chooseLayout(layout)

                model.perform {
                    await $0.saveLayout()
                }
            }
        }
    }

    func finishSelecting() {
        withAnimation(.snappy) {
            model.finishSelecting()
        }
    }
}
