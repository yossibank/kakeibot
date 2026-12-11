import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct RecordsFilterSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.themeStyle.corner) private var corner

    let model: RecordsModel

    var body: some View {
        VStack(spacing: Spacing.xl) {
            header

            CapsulePicker(selection: Bindable(model.state).fields.filterTab, options: tabOptions)

            if isEmpty {
                Text(emptyText)
                    .textFont(.footnote)
                    .foregroundStyle(Palette.subtext)
                    .frame(maxWidth: .infinity, minHeight: 120)
            } else {
                ScrollView {
                    if tab == .tag {
                        VStack(alignment: .leading, spacing: Spacing.l) {
                            ForEach(tagGroups) { group in
                                tagGroup(group)
                            }
                        }
                        .padding(.vertical, Spacing.xs)
                    } else {
                        LazyVGrid(columns: Self.columns, spacing: Spacing.m) {
                            ForEach(items(in: tab)) { item in
                                choice(item)
                            }
                        }
                        .padding(.vertical, Spacing.xs)
                        .sharesTextScale(id: items(in: tab).map(\.name))
                    }
                }
                .scrollIndicators(.hidden)
            }

            Spacer(minLength: 0)

            footer
        }
        .padding(.horizontal, Spacing.xl)
        .padding(.top, Spacing.xl)
        .padding(.bottom, Spacing.s)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .backdrop()
        .haptic(.selection, trigger: filter)
        .presentationDetents([.medium, .large])
        .presentationSizing(.tallForm)
    }
}

extension RecordsFilterSheet {
    struct TagGroup: Identifiable {
        let category: EntryCategory
        let icon: Icon?
        let tags: [TagLine<EntryTag.ID>.Item]
    }
}

private extension RecordsFilterSheet {
    struct Item: Identifiable {
        let id: AnyHashable
        let name: String
        let icon: Icon?
        let isOn: Bool
        let isShared: Bool
        let toggle: () -> Void
    }
}

extension RecordsFilterSheet {
    var list: EntryList? {
        model.input.list.value
    }

    var filter: EntryFilter {
        get {
            model.state.fields.filter
        }
        nonmutating set {
            model.state.fields.filter = newValue
        }
    }

    func toggle<ID: Hashable>(
        _ id: ID,
        in keyPath: WritableKeyPath<EntryFilter, Set<ID>>
    ) {
        if filter[keyPath: keyPath].contains(id) {
            filter[keyPath: keyPath].remove(id)
        } else {
            filter[keyPath: keyPath].insert(id)
        }
    }
}

private extension RecordsFilterSheet {
    var header: some View {
        HStack {
            RingButton(systemImage: "xmark") {
                dismiss()
            }
            .frame(width: Self.sideWidth, alignment: .leading)

            Spacer()

            SheetTitle("絞り込む")

            Spacer()

            Color.clear
                .frame(width: Self.sideWidth, height: 1)
        }
    }

    var footer: some View {
        HStack(spacing: Spacing.s) {
            if !filter.isEmpty {
                RecordsFilterClearButton {
                    withAnimation(.snappy) {
                        filter = EntryFilter()
                    }
                }
                .transition(.opacity)
            }

            PrimaryButton(showTitle) {
                dismiss()
            }
        }
    }

    func choice(_ item: Item) -> some View {
        let ring = item.isOn ? Palette.accent : Palette.line
        let fill = item.isOn ? Palette.lit.opacity(.subtle) : Color.clear
        let shape = RoundedRectangle(cornerRadius: corner.radius(Radius.l))

        return Button {
            withAnimation(.snappy) {
                item.toggle()
            }
        } label: {
            VStack(spacing: Spacing.s) {
                IconBadge(item.icon, size: 34)

                HStack(spacing: Spacing.xxs) {
                    Text(item.name)
                        .textFont(.caption2)
                        .foregroundStyle(Palette.text)
                        .sharedTextScale()

                    if item.isShared {
                        SharedMark()
                    }
                }
            }
            .frame(maxWidth: .infinity, minHeight: 72)
            .background(fill, in: shape)
            .overlay {
                shape
                    .stroke(ring, lineWidth: 1)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

private extension RecordsFilterSheet {
    static let sideWidth: CGFloat = 88

    static let columns = Array(
        repeating: GridItem(
            .flexible(),
            spacing: Spacing.m
        ),
        count: 4
    )

    var tab: RecordsModel.FilterTab {
        model.state.fields.filterTab
    }

    var showTitle: String {
        let count = model.output.shownEntryCount
        return count > 0 ? "\(count) 件を表示" : "該当なし"
    }

    var tabOptions: [CapsulePicker<RecordsModel.FilterTab>.Option] {
        let expense = tabTitle("支出", count: model.output.chosenCategoryCount(of: .expense))
        let income = tabTitle("収入", count: model.output.chosenCategoryCount(of: .income))
        let wallet = tabTitle("口座", count: filter.walletIds.count)
        let tag = tabTitle("タグ", count: filter.tagIds.count)

        return [
            .init(expense, value: .expense),
            .init(income, value: .income),
            .init(wallet, value: .wallet),
            .init(tag, value: .tag)
        ]
    }

    var isEmpty: Bool {
        switch tab {
        case .tag: tagGroups.isEmpty
        case .expense, .income, .wallet: items(in: tab).isEmpty
        }
    }

    var emptyText: String {
        switch tab {
        case .tag where !filter.categoryIds.isEmpty:
            "選んだカテゴリにはタグがありません"

        case .tag:
            "カテゴリの編集でタグを足すと、ここで選べます"

        case .expense, .income, .wallet:
            "選べるものがありません"
        }
    }

    var walletItems: [Item] {
        let wallets = list?.filterWallets ?? []

        return wallets.map { wallet in
            Item(
                id: wallet.id,
                name: wallet.name,
                icon: list?.icons[wallet.iconId],
                isOn: filter.walletIds.contains(wallet.id),
                isShared: list?.isShared(wallet) == true
            ) {
                toggle(wallet.id, in: \.walletIds)
            }
        }
    }

    func tabTitle(
        _ title: String,
        count: Int
    ) -> String {
        count > 0 ? "\(title) \(count)" : title
    }

    func items(in tab: RecordsModel.FilterTab) -> [Item] {
        switch tab {
        case .expense: categoryItems(.expense)
        case .income: categoryItems(.income)
        case .wallet: walletItems
        case .tag: []
        }
    }

    func categoryItems(_ kind: EntryCategory.Kind) -> [Item] {
        model.output.filterCategories(of: kind)
            .map { category in
                Item(
                    id: category.id,
                    name: category.name,
                    icon: list?.icons[category.iconId],
                    isOn: filter.categoryIds.contains(category.id),
                    isShared: false
                ) {
                    toggle(category.id, in: \.categoryIds)
                    keepShownTags()
                }
            }
    }
}

extension RecordsFilterSheet.TagGroup {
    var id: EntryCategory.ID {
        category.id
    }
}
