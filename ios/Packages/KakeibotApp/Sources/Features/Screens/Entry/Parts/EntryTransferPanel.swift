import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct EntryTransferPanel: View {
    @Environment(\.themeStyle.corner) private var corner

    let model: EntryModel
    let onPick: (EntryWalletPanel.Role) -> Void

    var body: some View {
        VStack(spacing: 0) {
            card(.source)

            HStack(spacing: 0) {
                EntryTransferLink()
                    .stroke(
                        Palette.accent.opacity(.medium),
                        style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [1, 4])
                    )
                    .frame(width: Self.iconSize)
                    .padding(.leading, Spacing.l)

                flow
                    .padding(.leading, Spacing.s)

                Spacer(minLength: 0)

                Button {
                    withAnimation(.snappy) {
                        model.swapWallets()
                    }
                } label: {
                    Image(systemName: "arrow.up.arrow.down")
                        .textFont(.caption, weight: .semibold)
                        .foregroundStyle(Palette.accent)
                        .frame(width: 32, height: 32)
                        .background(Palette.card, in: .circle)
                        .overlay {
                            Circle()
                                .stroke(Palette.accent.opacity(.medium), lineWidth: 1)
                        }
                        .contentShape(.circle)
                }
                .buttonStyle(.plain)
                .padding(.trailing, Spacing.xl)
            }
            .frame(height: 44)

            card(.destination)
        }
        .sharesTextScale(id: [model.state.payment.walletId, model.state.payment.toWalletId])
        .haptic(.selection, trigger: model.state.payment.toWalletId)
    }
}

private extension EntryTransferPanel {
    var flow: some View {
        HStack(spacing: Spacing.xs) {
            Image(systemName: "arrow.down")
                .sansFont(.caption2, weight: .heavy)

            if model.output.amount > 0 {
                AmountText(model.output.amount, font: .size(.caption), color: Palette.accentStrong)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .contentTransition(.numericText())
            }
        }
        .foregroundStyle(Palette.accent)
        .padding(.horizontal, Spacing.s)
        .frame(height: 24)
        .background(Palette.lit.opacity(.subtle), in: .capsule)
        .animation(.snappy, value: model.output.amount)
    }

    func card(_ role: EntryWalletPanel.Role) -> some View {
        let wallet = roleWallet(role)
        let shape = RoundedRectangle(cornerRadius: corner.radius(Radius.xl))

        return Button {
            onPick(role)
        } label: {
            HStack(spacing: Spacing.m) {
                cardIcon(wallet)

                ViewThatFits(in: .horizontal) {
                    HStack(spacing: Spacing.s) {
                        cardInfo(role, wallet: wallet)
                            .fixedSize()

                        Spacer(minLength: 8)

                        cardBalances(role, wallet: wallet)
                    }

                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        cardInfo(role, wallet: wallet)

                        cardBalances(role, wallet: wallet)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }

                DisclosureMark(.strongLink)
                    .foregroundStyle(Palette.hint)
            }
            .padding(.leading, Spacing.l)
            .padding(.trailing, Spacing.m)
            .padding(.vertical, Spacing.m)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(EntrySlip.cardFill, in: shape)
            .overlay {
                shape
                    .strokeBorder(Palette.accent.opacity(.medium), lineWidth: 1)
            }
            .overlay {
                shape
                    .inset(by: 1)
                    .stroke(EntrySlip.shine, lineWidth: 1)
            }
            .shadow(color: Palette.shadow.opacity(.soft), radius: 6, y: 3)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    func cardIcon(_ wallet: Wallet?) -> some View {
        let icon = wallet.flatMap { model.output.payment.icon(for: $0) }
        let iconShape = RoundedRectangle(cornerRadius: corner.radius(Radius.m))
        let tint = icon.flatMap { Color(hex: $0.color) } ?? Palette.accent

        return IconImage(icon, size: 22)
            .foregroundStyle(Palette.accent)
            .frame(width: Self.iconSize, height: Self.iconSize)
            .background(tint.opacity(.subtle), in: iconShape)
            .overlay {
                iconShape
                    .strokeBorder(tint.opacity(.medium), lineWidth: 1.5)
            }
    }

    func cardInfo(
        _ role: EntryWalletPanel.Role,
        wallet: Wallet?
    ) -> some View {
        let nameColor = wallet == nil ? Palette.hint : Palette.text

        return VStack(alignment: .leading, spacing: Spacing.xs) {
            roleTag(role)

            Text(wallet?.name ?? "選ぶ")
                .textFont(.subheadline, weight: .bold)
                .foregroundStyle(nameColor)
                .lineLimit(2)
                .sharedTextScale()
        }
    }

    func cardBalances(
        _ role: EntryWalletPanel.Role,
        wallet: Wallet?
    ) -> some View {
        let isOver = role == .source && model.output.isOverSourceBalance
        let balanceColor = isOver ? Palette.negative : Palette.subtext
        let current = wallet.flatMap(model.output.payment.currentLine)

        let after = wallet.flatMap { wallet in
            model.output.afterLine(of: wallet, isSource: role == .source)
        }

        let idleAfter = wallet.flatMap { wallet in
            model.output.payment.idleAfterLine(of: wallet, isSource: role == .source)
        }

        return Grid(
            alignment: .trailing,
            horizontalSpacing: Spacing.s,
            verticalSpacing: Spacing.xxs
        ) {
            if let current {
                balanceLine(current)
            }

            if let after {
                balanceLine(after)
            } else if let idleAfter {
                balanceLine(idleAfter)
                    .foregroundStyle(Palette.hint)
            }
        }
        .textFont(.caption)
        .lineLimit(1)
        .foregroundStyle(balanceColor)
        .fixedSize()
        .animation(.snappy, value: after)
    }

    @ViewBuilder
    func roleTag(_ role: EntryWalletPanel.Role) -> some View {
        let tag = Text(title(role))
            .textFont(.caption2, weight: .bold)
            .fixedSize()
            .padding(.horizontal, Spacing.s)
            .frame(height: 20)

        switch role {
        case .source:
            tag
                .foregroundStyle(Palette.backgroundBottom)
                .background(EntrySlip.gold, in: .capsule)

        case .destination:
            tag
                .foregroundStyle(Palette.accent)
                .overlay {
                    Capsule()
                        .strokeBorder(Palette.accent.opacity(.medium), lineWidth: 1)
                }
        }
    }

    func balanceLine(_ line: EntryPaymentModel.BalanceLine) -> some View {
        GridRow {
            Text(line.title)

            AmountText(line.amount, font: .size(.footnote))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .contentTransition(.numericText())
        }
    }
}

private extension EntryTransferPanel {
    static let iconSize: CGFloat = 44

    func roleWallet(_ role: EntryWalletPanel.Role) -> Wallet? {
        let id = role == .source ? model.state.payment.walletId : model.state.payment.toWalletId
        return model.output.payment.wallet(id)
    }

    func title(_ role: EntryWalletPanel.Role) -> String {
        switch role {
        case .source: model.output.walletTitle
        case .destination: EntryModel.destinationTitle
        }
    }
}

private struct EntryTransferLink: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.midX, y: rect.minY))
            path.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        }
    }
}
