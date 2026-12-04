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
        Color.clear
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.height
            } action: { height in
                layout.safeHeight = height
            }
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.safeAreaInsets.bottom
            } action: { inset in
                layout.bottomInset = min(layout.bottomInset ?? inset, inset)
            }
            .background {
                Color.clear
                    .ignoresSafeArea(.keyboard)
                    .ignoresSafeArea(.container, edges: .bottom)
                    .onGeometryChange(for: CGFloat.self) { proxy in
                        proxy.size.height
                    } action: { height in
                        layout.fullHeight = height
                    }
            }
            .overlay {
                content
                    .ignoresSafeArea(.keyboard)
                    .ignoresSafeArea(.container, edges: .bottom)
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
            .onChange(of: coveredHeight) { _, height in
                if height >= Self.minPadHeight {
                    layout.keyboardHeight = max(layout.keyboardHeight ?? 0, height)
                }
            }
    }
}

extension EntryItemSheet {
    struct Layout {
        var safeHeight: CGFloat = 0
        var fullHeight: CGFloat = 0
        var keyboardHeight: CGFloat?
        var bottomInset: CGFloat?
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
    static let slotHeight: CGFloat = 52
    static let contextHeight: CGFloat = 36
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

    var coveredHeight: CGFloat {
        layout.fullHeight - layout.safeHeight
    }

    var bottomInset: CGFloat {
        layout.bottomInset ?? 0
    }

    var padHeight: CGFloat {
        layout.keyboardHeight ?? Self.defaultPadHeight + bottomInset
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
        HStack(spacing: 8) {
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
        .padding(.horizontal, 20)
        .padding(.top, 20)
    }

    var receiptScroll: some View {
        ScrollViewReader { proxy in
            ScrollView {
                receipt
                    .contentShape(Rectangle())
                    .onTapGesture {}
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
            }
            .defaultScrollAnchor(isInputting ? .bottom : .top)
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
            Text("完了")
                .textFont(.body, weight: .bold)
                .foregroundStyle(Palette.accent)
                .padding(.horizontal, 16)
                .frame(minHeight: 40)
                .overlay {
                    Capsule()
                        .strokeBorder(Palette.outline, lineWidth: 1)
                }
                .contentShape(.capsule)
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
                .background(Palette.rose, in: .capsule)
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
