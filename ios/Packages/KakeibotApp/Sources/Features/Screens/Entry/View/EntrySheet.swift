import Core
import DesignSystem
import FeatureModels
import SwiftUI

public struct EntrySheet: View {
    @State var model: EntryModel
    @State var layout = Layout()
    @State var receipt: EntryReceiptFlow
    @State var voice: EntryVoiceFlow
    @State var notice: EntryNoticeModel

    @Environment(\.themeStyle.corner) var corner
    @Environment(\.isPro) var isPro
    @Environment(\.canScanReceipt) var canScanReceipt
    @Environment(\.openURL) var openURL
    @Environment(\.colorScheme) var colorScheme
    @Environment(\.dismiss) var dismiss

    @FocusState private var isMemoFocused: Bool

    private let onChange: (EntryChange) -> Void
    private let onContinue: (EntryChange) -> Void
    private let startsReceipt: Bool

    public init(
        model: EntryModel,
        startsReceipt: Bool = false,
        onChange: @escaping (EntryChange) -> Void = { _ in },
        onContinue: @escaping (EntryChange) -> Void = { _ in }
    ) {
        _model = State(initialValue: model)
        _notice = State(initialValue: model.newNoticeModel())
        _receipt = State(initialValue: model.newReceiptFlow())
        _voice = State(initialValue: model.newVoiceFlow())

        self.onChange = onChange
        self.onContinue = onContinue
        self.startsReceipt = startsReceipt
    }

    public var body: some View {
        FloatingInputReader { proxy in
            let screen = layers(in: proxy.size.height)

            presented(noticed(screen))
        }
    }
}

extension EntrySheet {
    struct Layout {
        var sheetWidth: CGFloat = 0
        var panelHeight: CGFloat = 0
        var slipGrowth: CGFloat = 0
        var bottomInset: CGFloat = 0
        var menuFrame: CGRect = .zero
    }
}

extension EntrySheet {
    nonisolated static let coordinateSpace = "EntrySheet"

    static let menuInset: CGFloat = 12
    static let liftInset: CGFloat = 12
    static let saveHeight: CGFloat = 56

    static var menuTransition: AnyTransition {
        .scale(scale: 0.92, anchor: .bottom).combined(with: .opacity)
    }

    var deck: EntryModel.Deck {
        model.state.presented.screen.deck
    }

    var today: LocalDate {
        model.input.today
    }

    var bannerBottom: CGFloat {
        layout.panelHeight + bottomGap - layout.bottomInset + 4
    }

    init(
        model: EntryModel,
        deck: EntryModel.Deck
    ) {
        self.init(model: model)

        model.place(deck)
    }

    var saveButtons: some View {
        EntryLiveSlot {
            HStack(spacing: Spacing.s) {
                PrimaryButton(model.output.saveTitle) {
                    guard !opensKeypadOnSave else {
                        show(.amount)
                        return
                    }

                    model.perform {
                        await $0.save()
                    }
                }
                .disabled(!model.output.canSave && !opensKeypadOnSave)

                if model.output.isEditing {
                    sideButton(
                        "もう一度",
                        systemImage: "doc.on.doc",
                        isEnabled: true
                    ) {
                        model.perform {
                            await $0.recordAgain()
                        }
                    }
                } else {
                    sideButton(
                        "続けて",
                        systemImage: "plus.square.on.square",
                        isEnabled: model.output.canSave
                    ) {
                        model.perform {
                            await $0.saveAndContinue()
                        }
                    }
                }
            }
        }
    }

    func editMemo(_ isEditing: Bool) {
        if !isEditing {
            isMemoFocused = false
        }

        withAnimation(Motion.quick) {
            model.editMemo(isEditing)
        }
    }

    func close() {
        if model.output.isChanged {
            model.confirmDiscard()
        } else {
            dismiss()
        }
    }

    func start(isFirst: Bool) {
        if isFirst {
            model.place(EntryModel.Deck.start(for: model.state.fields.type))
        }

        model.showSelectedCategory()

        if startsReceipt, showsReceiptButton {
            withAnimation(.snappy) {
                receipt.start(for: model, isPro: isPro)
            }
        }
    }

    func finish(_ change: EntryChange) {
        onChange(change)
        dismiss()
    }

    func showNext(after change: EntryChange) {
        onContinue(change)
        notice.show(change)
        show(EntryModel.Deck.start(for: model.state.fields.type))
    }
}

private extension EntrySheet {
    var content: some View {
        VStack(spacing: Spacing.m) {
            header
                .padding(.horizontal, Spacing.l)
                .padding(.top, Spacing.l)

            VStack(spacing: 0) {
                summary

                deckPanel
                    .padding(.horizontal, Spacing.s)
                    .padding(.bottom, bottomGap)
            }
            .padding(.horizontal, Spacing.s)
            .ignoresSafeArea(edges: .bottom)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    func layers(in height: CGFloat) -> some View {
        ZStack(alignment: .top) {
            fittedContent(in: height)
                .floatingInput(isPresented: model.state.presented.screen.isEditingMemo) {
                    editMemo(false)
                } card: {
                    EntryMemoCard(model: model, isFocused: $isMemoFocused) {
                        editMemo(false)
                    }
                }

            if let category = model.state.menuCategory {
                categoryMenuLayer(category, at: layout.menuFrame)
            }

            receiptLayer

            voiceNoticeLayer(bottom: bannerBottom)
        }
        .coordinateSpace(.named(Self.coordinateSpace))
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.width
        } action: { width in
            layout.sheetWidth = width
        }
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.safeAreaInsets.bottom
        } action: { inset in
            layout.bottomInset = inset
        }
    }

    @ViewBuilder
    func fittedContent(in height: CGFloat) -> some View {
        if height > 0, height < fitHeight {
            ScrollView {
                content
                    .frame(height: fitHeight)
            }
            .scrollIndicators(.hidden)
        } else {
            content
        }
    }

    func sideButton(
        _ title: String,
        systemImage: String,
        isEnabled: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: Spacing.xs) {
                Image(systemName: systemImage)
                    .sansFont(.callout)

                Text(title)
                    .textFont(.caption2, weight: .semibold)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .foregroundStyle(Palette.accent)
            .frame(width: Self.continueWidth, height: Self.saveHeight)
            .overlay {
                Capsule()
                    .stroke(Palette.accent.opacity(.medium), lineWidth: 1)
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(!isEnabled)
        .opacity(isEnabled ? 1 : 0.4)
    }
}

private extension EntrySheet {
    static let continueWidth: CGFloat = 64
    static let fitBase: CGFloat = 692

    var bottomGap: CGFloat {
        layout.bottomInset > 0 ? 20 : 8
    }

    var fitHeight: CGFloat {
        Self.fitBase + bottomGap - layout.bottomInset
    }

    var opensKeypadOnSave: Bool {
        deck != .amount && !model.output.isEditing && model.output.amount <= 0
    }
}

#Preview {
    let today = LocalDate(Date(), in: .current)

    if let parts = ScreenParts.preview() {
        EntrySheet(model: EntryModel(parts: parts, date: today))
    }
}
