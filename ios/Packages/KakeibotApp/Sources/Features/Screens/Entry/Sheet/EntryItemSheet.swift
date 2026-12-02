import Core
import DesignSystem
import FeatureModels
import SwiftUI

struct EntryItemSheet: View {
    @Environment(\.dismiss) private var dismiss

    let model: EntryModel

    @State var items: EntryItemModel
    @State var layout = Layout()

    @FocusState var focus: Field?

    @Environment(\.themeStyle.corner) var corner

    var body: some View {
        content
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
    }
}

extension EntryItemSheet {
    struct Layout {
        var scrollPosition = ScrollPosition()
        var scrollGeometry: ScrollGeometry?
        var slipHeight: CGFloat = 0
        var barHeight: CGFloat = 0
    }

    enum Field: Hashable {
        case store
        case name
    }
}

extension EntryItemSheet {
    static let discountIndent: CGFloat = 12
    static let taxModeWidth: CGFloat = 136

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
                    .onGeometryChange(for: CGFloat.self) { proxy in
                        proxy.size.height
                    } action: { height in
                        layout.slipHeight = height
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            } else {
                addBar
                    .onGeometryChange(for: CGFloat.self) { proxy in
                        proxy.size.height
                    } action: { height in
                        layout.barHeight = height
                    }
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

            RingButton(systemImage: "checkmark", style: .prominent) {
                dismiss()
            }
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
                    .padding(.horizontal, 20)
                    .padding(.vertical, 16)
            }
            .defaultScrollAnchor(isInputting ? .bottom : .top)
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .scrollPosition($layout.scrollPosition)
            .onScrollGeometryChange(for: ScrollGeometry.self) { geometry in
                geometry
            } action: { _, geometry in
                layout.scrollGeometry = geometry
            }
            .onOutcome(items.state.outcome) { target in
                withAnimation(.snappy) {
                    proxy.scrollTo(
                        EntryItemModel.Line.id(of: target),
                        anchor: target == .live
                            ? .bottom
                            : .top
                    )
                }
            }
        }
    }
}

private extension EntryItemSheet {
    func followStep() {
        if isInputting, items.state.presented.step == .name {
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
