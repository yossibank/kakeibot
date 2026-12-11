import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct EntryItemSheet: View {
    @Environment(\.dismiss) var dismiss

    let model: EntryModel

    @State var items: EntryItemModel
    @State var layout = Layout()

    @FocusState var focus: Field?

    @Environment(\.themeStyle.corner) var corner

    var body: some View {
        FloatingInputReader { _ in
            content
        }
        .onKeyboardOverlap { height in
            layout.overlap = height
        }
        .overlay {
            if items.state.presented.overlay.isShowing(.help) {
                EntryGuideCard(guide: .items) {
                    withAnimation(.snappy) {
                        items.state.presented.overlay.close(.help)
                    }
                }
            }
        }
        .presentationDragIndicator(.visible)
        .confirmsDiscard(
            when: items.output.hasUnfinishedDraft,
            isPresented: Bindable(items.state).presented.overlay[.discard]
        ) {
            dismiss()
        }
        .onDisappear {
            items.keepReadyDraft(in: model)
        }
        .task {
            await items.showSwipeHint(in: model)
        }
        .task(id: focusKey) {
            followStep()
        }
        .task(id: items.state.presented.closedRound) {
            settleClosedKeyboard()
        }
        .onChange(of: layout.overlap) { old, height in
            followKeyboard(from: old, to: height)
        }
    }
}

extension EntryItemSheet {
    struct Layout {
        var overlap: CGFloat = 0
        var keyboardHeight: CGFloat?
    }

    enum Field: Hashable {
        case store
        case name
    }
}

extension EntryItemSheet {
    static let discountIndent: CGFloat = 12
    static let markSize: CGFloat = 22
    static let countSize: CGFloat = 20
    static let strikeDuration = 0.2
    static let taxModeWidth: CGFloat = 136
    static let slotHeight: CGFloat = 56
    static let contextHeight: CGFloat = 36
    static let slotValueHeight: CGFloat = 22
    static let priceHeight: CGFloat = 44
    static let priceGap: CGFloat = 8
    static let defaultPadHeight: CGFloat = 300
    static let padBottom: CGFloat = 8
    static let minPadHeight = CompactKeypad.minHeight + padBottom

    static let taxModeOptions: [CapsulePicker<Bool>.Option] = [
        .init("外税", value: false),
        .init("内税", value: true)
    ]

    var draft: EntryItemModel.Draft {
        items.state.fields.draft
    }

    var isInputting: Bool {
        items.output.isInputting
    }

    var focusKey: [Int] {
        [
            items.state.presented.step.rawValue,
            isInputting ? 1 : 0,
            items.state.presented.keyboardRound
        ]
    }

    var padHeight: CGFloat {
        guard layout.overlap < Self.minPadHeight else {
            return layout.overlap
        }

        return layout.keyboardHeight ?? Self.defaultPadHeight
    }

    var amountPadHeight: CGFloat {
        let needed = Self.priceHeight + Self.priceGap + Self.minPadHeight
        return max(padHeight, needed)
    }

    var slotShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: corner.radius(Radius.m))
    }

    var doneShape: RoundedRectangle {
        RoundedRectangle(cornerRadius: corner.radius(Radius.m))
    }

    var receiptShape: EntryReceiptShape {
        EntryReceiptShape(tooth: 12, hasTopEdge: true)
    }

    var dateText: String {
        let date = model.state.payment.date
        return "\(date.year)/\(PeriodText.weekdayDate(date))"
    }

    init(
        model: EntryModel,
        isSlipOpen: Bool = false
    ) {
        self.init(
            model: model,
            items: model.newItemModel(isSlipOpen: isSlipOpen)
        )
    }

    init(
        model: EntryModel,
        items: EntryItemModel
    ) {
        _items = State(initialValue: items)

        self.model = model
    }
}

private extension EntryItemSheet {
    var content: some View {
        VStack(spacing: 0) {
            header

            receiptScroll

            if isInputting {
                slip
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            } else {
                bottomBar
            }
        }
        .background {
            Backdrop()
                .ignoresSafeArea()
                .onTapGesture {
                    leaveInput()
                }
        }
    }

    var header: some View {
        HStack(spacing: Spacing.s) {
            RingButton(systemImage: "questionmark") {
                withAnimation(.snappy) {
                    items.state.presented.overlay.show(.help)
                }
            }

            Spacer()

            if items.output.canRestore {
                undoButton
                    .transition(.scale.combined(with: .opacity))
            }

            doneButton
        }
        .overlay {
            SheetTitle("品目")
        }
        .padding(.horizontal, Spacing.xl)
        .padding(.top, Spacing.xl)
    }

    var receiptScroll: some View {
        ScrollViewReader { proxy in
            ScrollView {
                receipt
                    .contentShape(Rectangle())
                    .onTapGesture {
                        leaveInput()
                    }
                    .padding(.horizontal, Spacing.xl)
                    .padding(.top, Spacing.xxl)
                    .padding(.bottom, Spacing.l)
            }
            .defaultScrollAnchor(isInputting ? .bottom : .top)
            .defaultScrollAnchor(.top, for: .alignment)
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(isInputting ? .never : .interactively)
            .onTapGesture {
                leaveInput()
            }
            .onOutcome(items.state.outcome) { target in
                withAnimation(.snappy) {
                    proxy.scrollTo(items.output.lineId(of: target))
                }
            }
        }
    }

    var doneButton: some View {
        Button {
            if items.finish(in: model) {
                dismiss()
            }
        } label: {
            HStack(spacing: Spacing.xs) {
                Image(systemName: "checkmark")
                    .sansFont(.caption2, weight: .bold)

                Text("完了")
                    .textFont(.subheadline, weight: .bold)
                    .tracking(2)
            }
            .foregroundStyle(Palette.accentStrong)
            .padding(.horizontal, Spacing.m)
            .frame(minHeight: 40)
            .background(Palette.card, in: doneShape)
            .overlay {
                doneShape
                    .fill(Palette.lit.opacity(.subtle))
            }
            .overlay {
                doneShape
                    .strokeBorder(Palette.outline, lineWidth: 0.75)
            }
            .overlay {
                doneShape
                    .inset(by: 2.5)
                    .strokeBorder(Palette.hairline, lineWidth: 0.75)
            }
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
    }

    var undoButton: some View {
        RingButton(systemImage: "arrow.uturn.backward") {
            restore()
        }
        .overlay(alignment: .topTrailing) {
            Text("\(items.output.cancelledCount)")
                .textFont(.caption2, weight: .bold)
                .monospacedDigit()
                .contentTransition(.numericText())
                .foregroundStyle(Palette.paper)
                .frame(minWidth: Self.countSize, minHeight: Self.countSize)
                .background(Palette.negative, in: .capsule)
                .offset(x: 4, y: -4)
                .allowsHitTesting(false)
        }
    }
}

#Preview {
    if let parts = ScreenParts.preview() {
        let today = LocalDate(Date(), in: .current)

        EntryItemSheet(model: EntryModel(parts: parts, date: today))
    }
}
