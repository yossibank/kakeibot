import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct RecordsDayButtons: View {
    let model: RecordsModel
    let date: LocalDate
    let onOpenMarkMenu: (CGRect) -> Void

    var body: some View {
        let canReward = model.output.canReward(on: date)
        let hasReward = model.output.rewardTotal(on: date) > 0
        let stamp = model.output.stampIcon(on: date)

        if canReward, !hasReward, stamp == nil {
            RecordsMarkButton(action: onOpenMarkMenu) {
                emptyLabel("plus")
                    .tapArea(Self.tapOutsets)
            }
        } else {
            if canReward {
                Button {
                    model.present(.reward(date))
                } label: {
                    rewardLabel(hasReward: hasReward)
                        .tapArea(Self.tapOutsets)
                }
                .buttonStyle(.plain)
            }

            Button {
                model.present(.stamp(date))
            } label: {
                stampLabel(stamp)
                    .tapArea(Self.tapOutsets)
            }
            .buttonStyle(.plain)
        }
    }
}

extension RecordsDayButtons {
    static let tapOutsets = EdgeInsets(
        top: 9,
        leading: 6,
        bottom: 9,
        trailing: 6
    )
}

private extension RecordsDayButtons {
    @ViewBuilder
    func rewardLabel(hasReward: Bool) -> some View {
        if hasReward {
            Image(systemName: "gift.fill")
                .sansFont(.footnote)
                .foregroundStyle(Palette.background)
                .frame(width: 26, height: 26)
                .background(Palette.accent, in: .circle)
        } else {
            emptyLabel("gift")
        }
    }

    @ViewBuilder
    func stampLabel(_ stamp: Icon?) -> some View {
        if let stamp {
            IconSeal(stamp, size: 26)
        } else {
            emptyLabel("seal")
        }
    }

    func emptyLabel(_ systemImage: String) -> some View {
        Image(systemName: systemImage)
            .sansFont(.footnote)
            .foregroundStyle(Palette.subtext)
            .frame(width: 26, height: 26)
            .overlay {
                Circle()
                    .stroke(Palette.subtext.opacity(.muted), style: .dashed)
            }
    }
}
