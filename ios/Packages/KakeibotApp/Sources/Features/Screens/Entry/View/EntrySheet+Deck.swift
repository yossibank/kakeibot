import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntrySheet {
    struct QuickDay {
        let title: String
        let offset: Int
    }
}

extension EntrySheet {
    var deckPanel: some View {
        VStack(spacing: Self.panelInset) {
            ZStack(alignment: .top) {
                deckContent
                    .id(deck)
                    .transition(deckTransition)
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .frame(maxWidth: .infinity)
            .clipped()

            if showsRecent {
                recentRow
            } else {
                saveButtons
            }
        }
        .padding(Self.panelInset)
        .background {
            panelShape
                .fill(wellFill)
                .overlay {
                    panelShape
                        .strokeBorder(Palette.accent.opacity(.soft), lineWidth: 1)
                        .mask {
                            Rectangle()
                                .overlay(alignment: .topLeading) {
                                    legendGap
                                        .blendMode(.destinationOut)
                                }
                                .compositingGroup()
                        }
                }
        }
        .overlay(alignment: .topLeading) {
            deckLegend
        }
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.height
        } action: { height in
            layout.panelHeight = height

            if !model.state.presented.screen.isEditingMemo {
                layout.slipGrowth = slipGrowth(forPanel: height)
            }
        }
    }

    func show(_ next: EntryModel.Deck) {
        if next != .amount,
           voice.state.presented.step == .listening {
            cancelVoice()
        }

        withAnimation(.snappy) {
            model.show(next)
        }
    }

    func useRecent(_ entry: Entry) {
        model.applyRecent(entry)
        model.showSelectedCategory()
        show(.amount)
    }

    func useTransfer(_ transfer: Entry) {
        withAnimation(.snappy) {
            model.applyTransfer(transfer)
        }

        show(.amount)
    }

    func choose(
        _ wallet: Wallet,
        as role: EntryWalletPanel.Role
    ) {
        model.choose(wallet.id, as: role)
        showTransferDeck()
    }

    func showTransferDeck() {
        if model.state.fields.type == .transfer {
            show(.transfer)
        }
    }
}

private extension EntrySheet {
    @ViewBuilder
    var deckContent: some View {
        switch deck {
        case .category:
            ScrollView {
                categoryArea
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
            .padding(.top, Self.legendSpace)

        case .transfer:
            ScrollView {
                transferArea
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
            .padding(.top, Self.legendSpace + Self.transferGap)

        case .amount, .fee, .refund:
            amountDeck

        case let .wallet(role):
            EntryWalletPanel(model: model, role: role) { wallet in
                choose(wallet, as: role)
            } onEdit: { wallet in
                open(.editWallet(wallet.id))
            } onAdd: {
                open(.newWallet(role))
            }

        case .date:
            ScrollView {
                dateDeck
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
            .padding(.top, Self.legendSpace)
        }
    }

    var amountDeck: some View {
        VStack(spacing: Spacing.m) {
            if deck == .fee {
                FeeChoiceRow(
                    choices: model.output.payment.feeChoices,
                    selection: model.output.fee
                ) { amount in
                    model.setFee(amount)
                }
                .padding(.top, Self.legendSpace)
            } else if deck == .refund {
                refundNote
                    .padding(.top, Self.legendSpace)
            } else if !voice.output.isActive {
                itemRow
                    .frame(height: Self.amountTitleHeight)
            }

            EntryLiveSlot {
                if voice.output.isActive {
                    voiceCard
                        .transition(.opacity)
                } else {
                    Keypad(
                        calculator: model.output.activeCalculator,
                        maxKeyHeight: Self.maxKeyHeight
                    ) { key in
                        model.press(key)
                    }
                }
            }
        }
        .animation(.snappy, value: voice.output.isActive)
    }

    @ViewBuilder
    var itemRow: some View {
        if !model.output.showsItems {
            Color.clear
        } else if model.state.receipt.list.isEmpty {
            HStack(spacing: Spacing.s) {
                if model.output.offersRefund {
                    pill("あとで戻るお金", systemImage: "arrow.uturn.backward") {
                        show(.refund)
                    }
                }

                Spacer(minLength: 0)

                pill("品目に分ける", systemImage: "plus") {
                    open(.newItem)
                }
            }
        } else {
            HStack(spacing: Spacing.s) {
                EntryItemButton(
                    count: model.state.receipt.count,
                    total: model.state.receipt.totals.total,
                    adjustment: model.output.itemAdjustment
                ) {
                    open(.items)
                }

                if model.output.offersRefund {
                    pill("戻るお金", systemImage: "arrow.uturn.backward") {
                        show(.refund)
                    }
                }
            }
        }
    }

    var refundNote: some View {
        HStack(spacing: Spacing.s) {
            Text("予算には自分の分だけを数えます")
                .textFont(.caption)
                .foregroundStyle(Palette.subtext)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Spacer(minLength: 8)

            ChipButton("なしにする") {
                withAnimation(.snappy) {
                    model.clearRefund()
                }
            }
        }
    }

    func pill(
        _ title: String,
        systemImage: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: Spacing.xs) {
                Image(systemName: systemImage)
                    .textFont(.caption2, weight: .heavy)
                    .foregroundStyle(Palette.backgroundBottom)
                    .frame(width: 20, height: 20)
                    .background(Self.pillMark, in: .circle)

                Text(title)
                    .lineLimit(1)
                    .fixedSize()
                    .textFont(.caption, weight: .bold)
                    .foregroundStyle(Palette.accent)
            }
            .padding(.leading, Spacing.xs)
            .padding(.trailing, Spacing.m)
            .padding(.vertical, Spacing.xs)
            .background(Self.pillFill, in: .capsule)
            .overlay {
                Capsule()
                    .stroke(Palette.accent.opacity(.medium), lineWidth: 1)
            }
            .contentShape(.capsule)
        }
        .buttonStyle(.plain)
    }
}

private extension EntrySheet {
    static let panelInset: CGFloat = 12
    static let amountTitleHeight: CGFloat = 28
    static let transferGap: CGFloat = 8
    static let maxKeyHeight: CGFloat = 64

    static var panelNeed: CGFloat {
        let chips = ChipButton<ChipLabel>.Size.regular.height
        let calendar = MonthCalendar.height(isCompact: true)
        let dateDeck = legendSpace + chips + dateSpacing + calendar
        return panelInset * 3 + saveHeight + dateDeck
    }

    static var pillMark: LinearGradient {
        LinearGradient(
            colors: [Palette.goldLight, Palette.goldFace],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
    }

    static var pillFill: LinearGradient {
        LinearGradient(
            colors: [Palette.lit.opacity(.subtle), .clear],
            startPoint: .top,
            endPoint: .bottom
        )
    }

    var deckTransition: AnyTransition {
        let isForward = model.state.presented.screen.isForward
        let entering: Edge = isForward ? .trailing : .leading
        let leaving: Edge = isForward ? .leading : .trailing

        return .asymmetric(
            insertion: .move(edge: entering).combined(with: .opacity),
            removal: .move(edge: leaving).combined(with: .opacity)
        )
    }

    var wellFill: AnyShapeStyle {
        guard colorScheme == .dark else {
            return AnyShapeStyle(Palette.cardTop)
        }

        let sunken = Palette.panel
            .mix(with: Palette.accent, by: 0.02)
            .shadow(.inner(color: Palette.shadow.opacity(.faint), radius: 4, y: 2))

        return AnyShapeStyle(sunken)
    }

    var panelShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: corner.radius(Radius.xl))
    }

    func slipGrowth(forPanel height: CGFloat) -> CGFloat {
        let spare = height + layout.slipGrowth - Self.panelNeed
        return min(max(spare, 0), EntrySlip.growthLimit)
    }
}
