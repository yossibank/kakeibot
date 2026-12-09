import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct ReviewSharesSheet: View {
    @Environment(\.dismiss) private var dismiss

    let share: ReviewModel.Share
    let periodTitle: String
    let rows: [EntryRowItem]
    let onOpen: (Entry.ID) -> Void

    var body: some View {
        VStack(spacing: Spacing.l) {
            SheetHeader {
                dismiss()
            } title: {
                Text(periodTitle)
                    .displayFont(.body)
                    .foregroundStyle(Palette.accent)
            }

            summary

            ScrollView {
                LazyVStack(spacing: 0) {
                    ForEach(rows) { row in
                        Button {
                            onOpen(row.id)
                        } label: {
                            EntryRow(
                                icon: row.icon,
                                title: row.title,
                                tag: row.tag,
                                detail: row.detail,
                                route: row.route.map(EntryRow.Route.init),
                                memo: row.memo,
                                amount: row.amount,
                                type: row.type,
                                isRecurring: row.isRecurring
                            )
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                        .topHairline()
                    }
                }
                .padding(.horizontal, Spacing.l)
                .card()
                .sharesTextScale(id: rows)
            }
            .scrollIndicators(.hidden)
        }
        .padding(.horizontal, Spacing.xl)
        .padding(.top, Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .backdrop()
        .presentationSizing(.tallForm)
    }
}

private extension ReviewSharesSheet {
    var summary: some View {
        HStack(spacing: Spacing.m) {
            badge

            Text(share.name)
                .textFont(.headline)
                .foregroundStyle(Palette.accentStrong)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Spacer()

            AmountText(share.amount, font: .size(.headline), color: Palette.accentStrong)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
        }
        .padding(.horizontal, Spacing.xs)
    }

    @ViewBuilder
    var badge: some View {
        switch share.id {
        case .recurring:
            IconBadge(systemImage: "repeat", size: 40)
        case .month:
            IconBadge(systemImage: "calendar", size: 40)
        case .category, .wallet, .move, .factor:
            IconBadge(share.icon, size: 40)
        }
    }
}
