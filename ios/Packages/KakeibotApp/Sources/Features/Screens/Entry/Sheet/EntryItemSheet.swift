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
            .overlay {
                content
                    .onGeometryChange(for: CGFloat.self) { proxy in
                        proxy.size.height
                    } action: { height in
                        layout.fullHeight = height
                    }
                    .ignoresSafeArea(.keyboard)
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
            .task {
                await items.showSwipeHint(in: model)
            }
            .onAppear {
                followStep()
            }
            .onChange(of: items.state.presented.step) {
                followStep()
            }
            .onChange(of: items.state.presented.isSlipOpen) {
                followStep()
            }
            .onChange(of: coveredHeight) { _, height in
                if height >= Self.minPadHeight {
                    layout.keyboardHeight = height
                }
            }
    }
}

extension EntryItemSheet {
    struct Layout {
        var safeHeight: CGFloat = 0
        var fullHeight: CGFloat = 0
        var keyboardHeight: CGFloat?
        var viewportHeight: CGFloat = 0
        var writeInBottom: CGFloat = 0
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
    static let fadeLength: CGFloat = 16
    static let strikeDuration = 0.2
    static let taxModeWidth: CGFloat = 136
    static let taxRateWidth: CGFloat = 160
    static let receiptSpace = "receipt"
    static let stripHeight: CGFloat = 44
    static let defaultPadHeight: CGFloat = 300
    static let padBottom: CGFloat = 8
    static let minPadHeight = CompactKeypad.minHeight + padBottom

    static let taxModeOptions: [CapsulePicker<Bool>.Option] = [
        .init("外税", value: false),
        .init("内税", value: true)
    ]

    static let taxRateOptions: [CapsulePicker<EntryItem.TaxRate?>.Option] = [
        .init("税込", value: nil),
        .init("8%", value: .reduced),
        .init("10%", value: .standard)
    ]

    var draft: EntryItemModel.Draft {
        items.state.fields.draft
    }

    var isInputting: Bool {
        items.output.isInputting
    }

    var coveredHeight: CGFloat {
        layout.fullHeight - layout.safeHeight
    }

    var isWriteInHidden: Bool {
        layout.viewportHeight > 0 && layout.writeInBottom > layout.viewportHeight
    }

    var padHeight: CGFloat {
        layout.keyboardHeight ?? Self.defaultPadHeight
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
                    focus = nil
                }
        }
    }

    var header: some View {
        HStack {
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
        }
        .overlay {
            SheetTitle("品目")
        }
        .padding(.horizontal, 20)
        .padding(.top, 20)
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

    var receiptScroll: some View {
        ScrollViewReader { proxy in
            ScrollView {
                receipt
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
                    .coordinateSpace(.named(Self.receiptSpace))
            }
            .onGeometryChange(for: CGFloat.self) { proxy in
                proxy.size.height
            } action: { height in
                layout.viewportHeight = height
            }
            .defaultScrollAnchor(isInputting ? .bottom : .top)
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(isInputting ? .never : .interactively)
            .edgeFade(Self.fadeLength, edges: isInputting ? .top : .all)
            .onOutcome(items.state.outcome) { target in
                withAnimation(.snappy) {
                    proxy.scrollTo(items.output.lineId(of: target))
                }
            }
        }
    }
}

private extension EntryItemSheet {
    func followStep() {
        if isInputting, items.output.isNaming {
            focus = .name
        } else if focus == .name {
            focus = nil
        }
    }
}

#Preview {
    if let parts = ScreenParts.preview() {
        let today = LocalDate(Date(), in: .current)

        EntryItemSheet(model: EntryModel(parts: parts, date: today))
    }
}
