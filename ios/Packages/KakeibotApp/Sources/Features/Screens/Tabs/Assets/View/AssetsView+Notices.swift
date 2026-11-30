import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension AssetsView {
    static let unpaidTapOutsets = EdgeInsets(
        top: 8,
        leading: 0,
        bottom: 8,
        trailing: 0
    )

    func adjustNotice(of row: AssetsModel.WalletRow) -> some View {
        let shape = RoundedRectangle(cornerRadius: corner.radius(12))

        return Button {
            model.present(.adjustment(row))
        } label: {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) {
                    adjustMessage(showsReason: true)

                    Spacer(minLength: 8)

                    adjustAction(fills: false)
                }

                HStack(spacing: 8) {
                    adjustMessage(showsReason: false)

                    Spacer(minLength: 8)

                    adjustAction(fills: false)
                }

                VStack(alignment: .leading, spacing: 12) {
                    adjustMessage(showsReason: true)

                    adjustAction(fills: true)
                }
            }
            .padding(12)
            .background(Palette.rose.opacity(.faint), in: shape)
            .overlay {
                shape
                    .strokeBorder(Palette.rose.opacity(.soft), lineWidth: 1)
            }
            .contentShape(shape)
        }
        .buttonStyle(.plain)
    }

    func adjustAction(fills: Bool) -> some View {
        Text("残高を合わせる")
            .textFont(.caption, weight: .bold)
            .lineLimit(1)
            .padding(.horizontal, 12)
            .frame(maxWidth: fills ? .infinity : nil)
            .frame(height: 32)
            .goldBackground()
    }

    func adjustMessage(showsReason: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Image(systemName: "exclamationmark.circle.fill")
                .sansFont(.body)
                .foregroundStyle(Palette.rose)

            VStack(alignment: .leading, spacing: 4) {
                Text("手持ちがマイナスです")
                    .textFont(.caption, weight: .bold)
                    .foregroundStyle(Palette.rose)

                if showsReason {
                    Text("記録と手元のお金がずれています")
                        .textFont(.caption2)
                        .foregroundStyle(Palette.subtext)
                }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder
    func unpaidLink(of rows: [AssetsModel.WalletRow]) -> some View {
        let count = rows.unpaidCount

        if count > 0 {
            Button {
                model.present(.entries(.unpaid(rows)))
            } label: {
                HStack(spacing: 4) {
                    Label(
                        "未払いの記録を見る（\(count) 件）",
                        systemImage: "list.bullet"
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)

                    DisclosureMark(.strongLink)
                }
                .textFont(.caption2)
                .foregroundStyle(Palette.accent)
                .padding(.leading, 44)
                .padding(.top, -4)
                .padding(.bottom, 4)
                .frame(maxWidth: .infinity, alignment: .leading)
                .tapArea(Self.unpaidTapOutsets)
            }
            .buttonStyle(.plain)
        }
    }
}
