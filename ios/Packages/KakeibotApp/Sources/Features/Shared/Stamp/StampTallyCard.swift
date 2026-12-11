import Core
import DesignSystem
import SwiftUI

struct StampTallyCard: View {
    let tallies: [StampBook.Tally]
    let emptyText: String
    let onOpen: (StampBook.Tally) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.xs) {
            CardHeader("押したスタンプ")

            if tallies.isEmpty {
                Text(emptyText)
                    .textFont(.footnote)
                    .foregroundStyle(Palette.subtext)
            } else {
                LazyVGrid(columns: Self.columns, alignment: .leading) {
                    ForEach(tallies) { tally in
                        Button {
                            onOpen(tally)
                        } label: {
                            HStack(spacing: Spacing.s) {
                                IconSeal(tally.icon, size: 28)

                                Text("×\(tally.count)")
                                    .displayFont(.callout)
                                    .monospacedDigit()
                                    .foregroundStyle(Palette.accentStrong)
                            }
                            .contentShape(.rect)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
        .padding(.horizontal, Spacing.l)
        .padding(.bottom, Spacing.l)
        .frame(maxWidth: .infinity, alignment: .leading)
        .card()
    }
}

private extension StampTallyCard {
    static let columns = [
        GridItem(.adaptive(minimum: 72), spacing: Spacing.m, alignment: .leading)
    ]
}
