import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension EntrySheet {
    var sheetBinding: Binding<EntryModel.Sheet?> {
        Binding {
            model.state.sheet
        } set: { sheet in
            if let sheet {
                model.open(sheet)
            } else {
                model.closeSheet()
            }
        }
    }

    func noticed(_ content: some View) -> some View {
        content
            .haptic(
                .impact(weight: .medium),
                trigger: model.state.menuCategory
            ) { _, category in
                category != nil
            }
            .onChange(of: voice.output.isActive) {
                if voice.output.isActive {
                    show(.amount)
                }
            }
            .haptic(.impact(weight: .light), trigger: voice.state.rounds.starts)
            .haptic(.impact(weight: .light), trigger: voice.state.rounds.ends)
            .errorBanner(model.state.notices.error, bottom: bannerBottom)
            .deletionNotice(
                model.state.notices.deletion,
                bottom: bannerBottom
            ) { deletion in
                model.perform {
                    await $0.restore(deletion)
                    await $0.reloadWallets()
                }
            }
            .undoNotice(
                model.state.notices.hiddenCategory,
                bottom: bannerBottom
            ) { hidden in
                model.perform {
                    await $0.showCategory(hidden)
                }
            }
            .onOutcome(model.state.outcome) { outcome in
                receive(outcome)
            }
            .onOutcome(receipt.state.outcome) { outcome in
                receive(outcome)
            }
            .entryNotice(
                notice,
                above: bannerBottom - 12,
                clearsOnTap: false
            )
            .onChange(of: notice.state.notice) {
                if notice.state.notice == .undone {
                    model.perform {
                        await $0.reloadWallets()
                    }
                }
            }
    }

    func presented(_ content: some View) -> some View {
        content
            .proOffer(receipt.state.presented.offer.current, presentsInSheet: true) {
                receipt.closeOffer()
            } onUnlock: {
                receipt.closeOffer()
            }
            .fullScreenCover(isPresented: isScanningReceipt) {
                receiptCamera
            }
            .backdrop()
            .modifier(
                EntryDiscardGuard(
                    isPresented: Bindable(model.state).presented.overlay[.discard],
                    model: model
                ) {
                    dismiss()
                }
            )
            .sheet(item: sheetBinding, onDismiss: reloadAfterSheet) { sheet in
                sheetContent(for: sheet)
            }
            .task {
                await model.start()
            }
            .task {
                await model.observeHistory()
            }
            .task {
                await voice.checkAvailability()
            }
            .modifier(EntryTodayFollower(model: model))
            .onDisappear {
                voice.perform {
                    await $0.cancel()
                }
            }
    }

    @ViewBuilder
    func sheetContent(for sheet: EntryModel.Sheet) -> some View {
        switch sheet {
        case let .newWallet(role):
            WalletEditSheet(model: model.newWalletModel()) { wallet in
                model.receive(wallet, as: role)
            }

        case let .editWallet(id):
            WalletEditSheet(model: model.editWalletModel(id)) { _ in
            } onDelete: { deletion in
                model.receive(deletion)
            }

        case .items:
            EntryItemSheet(model: model)

        case .newItem:
            EntryItemSheet(model: model, isSlipOpen: true)

        case .newCategory:
            CategoryEditSheet(model: model.newCategoryModel()) { category in
                model.perform {
                    await $0.addCategory(category.id)
                }
            }

        case let .editCategory(category):
            CategoryEditSheet(model: model.editCategoryModel(category)) { _ in
            } onDelete: { deletion in
                model.receive(deletion)
            }

        case let .addTag(category):
            CategoryEditSheet(
                model: model.editCategoryModel(category),
                startsAddingTag: true
            ) { _ in
            } onDelete: { deletion in
                model.receive(deletion)
            }

        case .newTemplate:
            TemplateEditSheet(model: model.newTemplateModel())

        case .categories:
            NavigationStack {
                CategoryListView(
                    parts: model.childParts(),
                    kind: model.output.categoryKind
                )
                .toolbar(.hidden, for: .navigationBar)
            }
        }
    }

    func open(_ sheet: EntryModel.Sheet) {
        model.open(sheet)
    }

    func reloadAfterSheet() {
        model.perform {
            await $0.reloadAfterSheet()
        }
    }

    func receive(_ outcome: EntryModel.Outcome) {
        switch outcome {
        case let .ready(isFirst):
            start(isFirst: isFirst)

        case let .closed(change):
            finish(change)

        case let .continued(change):
            showNext(after: change)

        case .categoryMoved:
            model.showSelectedCategory()

        case .categoryAdded:
            withAnimation(.snappy) {
                model.showSelectedCategory()
            }

        case .walletChosen:
            showTransferDeck()
        }
    }

    func receive(_ outcome: EntryReceiptFlow.Outcome) {
        if case let .read(itemCount, _) = outcome,
           itemCount > 0 {
            open(.items)
        }
    }
}
