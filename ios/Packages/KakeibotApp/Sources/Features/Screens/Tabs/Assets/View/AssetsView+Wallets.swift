import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension AssetsView {
    func walletGroup(
        _ title: String,
        sections: [AssetsModel.WalletSection],
        addNote: String,
        onAdd: @escaping () -> Void
    ) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            CardHeader(title, note: sections.isEmpty ? nil : "\(sections.rowCount) 口座")

            if sections.isEmpty {
                Text("口座を追加すると、ここに並びます")
                    .textFont(.footnote)
                    .foregroundStyle(Palette.subtext)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.bottom, Spacing.s)
            } else {
                AmountText(
                    sections.total,
                    font: .size(.title, weight: .bold),
                    color: Palette.accentStrong
                )
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .padding(.bottom, Spacing.xs)
            }

            ForEach(sections) { section in
                walletSection(section)
                    .topHairline()
            }

            addWalletRow(note: addNote, action: onAdd)
                .topHairline()
        }
        .padding(.horizontal, Spacing.l)
        .card()
    }
}

private extension AssetsView {
    func walletSection(_ section: AssetsModel.WalletSection) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .firstTextBaseline) {
                Text(Self.title(of: section.role))
                    .textFont(.caption, weight: .semibold)
                    .foregroundStyle(Palette.subtext)

                Spacer(minLength: 8)

                if section.rows.count > 1 {
                    AmountText(
                        section.total,
                        font: .size(.footnote, weight: .semibold),
                        color: Palette.subtext
                    )
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                }
            }
            .padding(.top, Spacing.m)
            .padding(.bottom, Spacing.xs)

            ForEach(section.rows) { row in
                Button {
                    onOpenWallet(row.wallet.id)
                } label: {
                    walletRow(row)
                }
                .buttonStyle(.plain)
            }

            if section.role == .card {
                unpaidLink(of: section.rows)
            }
        }
        .padding(.bottom, Spacing.xs)
        .sharesTextScale(id: section.rows.map(\.wallet.name))
    }

    func walletRow(_ row: AssetsModel.WalletRow) -> some View {
        VStack(alignment: .leading, spacing: Spacing.s) {
            HStack(spacing: Spacing.m) {
                HStack(alignment: .top, spacing: Spacing.m) {
                    IconBadge(row.icon, size: 32)

                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        walletLine(row)

                        debtDetail(of: row)
                    }
                    .frame(minHeight: 32)
                }

                DisclosureMark()
            }

            if row.needsAdjustment {
                adjustNotice(of: row)
                    .padding(.leading, 44)
            }
        }
        .padding(.vertical, Spacing.s)
        .contentShape(.rect)
    }

    func walletLine(_ row: AssetsModel.WalletRow) -> some View {
        let label = Self.label(of: row)
        let nameWidth = label == nil ? Self.nameMinWidth : Self.labeledNameMinWidth

        return HStack(alignment: .firstTextBaseline, spacing: Spacing.s) {
            walletName(row)
                .frame(minWidth: nameWidth, alignment: .leading)

            Spacer(minLength: 0)

            HStack(alignment: .firstTextBaseline, spacing: Spacing.xs) {
                if let label {
                    walletLabel(label)
                }

                walletBalance(row)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .layoutPriority(1)
        }
    }

    func walletName(_ row: AssetsModel.WalletRow) -> some View {
        HStack(spacing: Spacing.xs) {
            Text(row.wallet.name)
                .textFont(.subheadline)
                .foregroundStyle(Palette.text)
                .sharedTextScale()

            if model.output.list?.isShared(row.wallet) == true {
                SharedMark()
            }
        }
    }

    func walletLabel(_ label: String) -> some View {
        Text(label)
            .textFont(.caption2)
            .foregroundStyle(Palette.subtext)
            .fixedSize()
    }

    func walletBalance(_ row: AssetsModel.WalletRow) -> some View {
        AmountText(
            row.balance,
            font: .size(.subheadline, weight: .semibold),
            color: Self.amountColor(of: row)
        )
    }

    func addWalletRow(
        note: String,
        action: @escaping () -> Void
    ) -> some View {
        let shape = RoundedRectangle(cornerRadius: corner.radius(32 * 0.3), style: .continuous)

        return Button(action: action) {
            HStack(spacing: Spacing.m) {
                shape
                    .fill(Palette.faint)
                    .overlay {
                        shape
                            .stroke(Palette.outline, style: .dashed)
                    }
                    .overlay {
                        Image(systemName: "plus")
                            .sansFont(.footnote, weight: .semibold)
                            .foregroundStyle(Palette.accent)
                    }
                    .frame(width: 32, height: 32)

                VStack(alignment: .leading, spacing: Spacing.xxs) {
                    Text("新しい口座を追加")
                        .textFont(.subheadline, weight: .semibold)
                        .foregroundStyle(Palette.accentStrong)

                    Text(note)
                        .textFont(.caption2)
                        .foregroundStyle(Palette.subtext)
                }
                .lineLimit(1)

                Spacer(minLength: 8)

                DisclosureMark()
            }
            .padding(.vertical, Spacing.m)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }
}

private extension AssetsView {
    static let nameMinWidth: CGFloat = 64
    static let labeledNameMinWidth: CGFloat = 48

    static func title(of role: Wallet.Kind.Role) -> String {
        switch role {
        case .onHand: "手持ち"
        case .card: "カードの未払い"
        case .investment: "投資"
        case .loan: "借入"
        }
    }

    static func label(of row: AssetsModel.WalletRow) -> String? {
        row.wallet.kind.role.balanceLabel(row.balance)
    }

    static func amountColor(of row: AssetsModel.WalletRow) -> Color {
        row.wallet.kind.role.balanceColor(row.balance)
    }
}
