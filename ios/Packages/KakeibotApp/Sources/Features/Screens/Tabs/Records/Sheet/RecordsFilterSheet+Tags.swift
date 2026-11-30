import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension RecordsFilterSheet {
    var tagGroups: [TagGroup] {
        model.output.filterTagCategories.compactMap { category in
            let items = model.output.filterTags(in: category.id)
                .map { TagLine.Item(id: $0.id, name: $0.name) }

            guard !items.isEmpty else {
                return nil
            }

            return TagGroup(
                category: category,
                icon: list?.icons[category.iconId],
                tags: items
            )
        }
    }

    func tagGroup(_ group: TagGroup) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 8) {
                IconBadge(group.icon, size: 22)

                Text(group.category.name)
                    .textFont(.caption)
                    .foregroundStyle(Palette.subtext)
            }
            .padding(.leading, 8)

            TagRows(group.tags, selection: filter.tagIds) { id in
                withAnimation(.snappy) {
                    toggle(id, in: \.tagIds)
                }
            }
        }
    }

    func keepShownTags() {
        filter.tagIds.formIntersection(model.output.shownFilterTagIds)
    }
}
