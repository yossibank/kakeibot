import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension HomeView {
    var templateCard: some View {
        VStack(alignment: .leading, spacing: Spacing.m) {
            HomeTemplateHeaderLayout(spacing: Spacing.s) {
                SectionTitle("テンプレート")

                CapsulePicker(
                    selection: Bindable(model.state).fields.templateType,
                    options: Self.typeOptions,
                    size: .small
                )

                Button("すべて") {
                    onAction(.openSetup(.templates))
                }
                .textFont(.caption)
                .foregroundStyle(Palette.accent)
                .frame(minHeight: 44)
            }
            .padding(.top, Spacing.s)

            if model.output.templates.isEmpty {
                AddButton("テンプレートを作る") {
                    onAction(.addTemplate)
                }
            } else {
                templateTools

                templateShelf
            }
        }
        .padding(.horizontal, Spacing.l)
        .padding(.bottom, Spacing.l)
        .card()
    }
}

private extension HomeView {
    var templateTools: some View {
        HStack(spacing: Spacing.s) {
            Text("押すとすぐ記録")
                .textFont(.caption2)
                .foregroundStyle(Palette.subtext)

            Spacer()

            if model.output.templates.count > 1 {
                HomeTemplateOrderButton(title: model.input.templateOrder.title) { frame in
                    onAction(.openOrderMenu(frame))
                }
                .layoutPriority(1)
            }

            ToolButton(systemImage: "plus") {
                onAction(.addTemplate)
            }
        }
    }

    var templateShelf: some View {
        ScrollView(.horizontal) {
            VStack(alignment: .leading, spacing: Spacing.m) {
                ForEach(Array(shelfRows.enumerated()), id: \.offset) { _, row in
                    HStack(spacing: Spacing.m) {
                        ForEach(row) { template in
                            CappedWidthLayout(maxWidth: shelfCardWidth) {
                                templateButton(template)
                            }
                        }
                    }
                }
            }
        }
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.width
        } action: { width in
            layout.shelfWidth = width - Self.shelfMargin * 2
        }
        .scrollIndicators(.hidden)
        .contentMargins(.horizontal, Self.shelfMargin, for: .scrollContent)
        .contentMargins(.vertical, 8, for: .scrollContent)
        .scrollClipDisabled()
        .mask {
            Rectangle()
                .padding(.vertical, -Self.shadowRoom)
        }
        .padding(.horizontal, -Self.shelfMargin)
        .padding(.vertical, -8)
    }

    func templateButton(_ template: EntryTemplate) -> some View {
        Button {
            onAction(.useTemplate(template))
        } label: {
            TemplateRowCard(
                icon: model.output.icon(for: template),
                name: template.name,
                detail: model.output.detail(for: template),
                amount: template.amount,
                fit: .hug
            )
        }
        .buttonStyle(.plain)
    }
}

private extension HomeView {
    static let shadowRoom: CGFloat = 32
    static let shelfMargin: CGFloat = 16

    static let typeOptions: [CapsulePicker<Entry.Kind>.Option] = [
        .init("支出", value: .expense),
        .init("収入", value: .income)
    ]

    var shelfRows: [[EntryTemplate]] {
        let templates = model.output.templates

        guard templates.count > 2 else {
            return [templates]
        }

        let indexed = templates.enumerated()
        let top = indexed.filter { $0.offset.isMultiple(of: 2) }.map(\.element)
        let bottom = indexed.filter { !$0.offset.isMultiple(of: 2) }.map(\.element)

        return [top, bottom]
    }

    var shelfCardWidth: CGFloat {
        layout.shelfWidth > 0 ? layout.shelfWidth * 0.85 : .infinity
    }
}
