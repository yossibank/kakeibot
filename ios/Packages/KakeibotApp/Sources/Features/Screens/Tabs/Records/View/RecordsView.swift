import Core
import DesignSystem
import FeatureModels
import SwiftUI

public struct RecordsView: View {
    @Bindable var model: RecordsModel

    @State var layout = Layout()

    @FocusState var isSearchFocused: Bool

    let onOpenEntry: (Entry.ID) -> Void
    let onAddEntry: (LocalDate) -> Void
    let onOpenRecurring: (Recurring.ID) -> Void
    let onDeleteEntries: ([Entry.ID]) -> Void
    let onChangeEntries: ([Entry.ID], EntryBatchChange) -> Void

    private let onDeleteAdjustment: (Deletion) -> Void

    public init(
        model: RecordsModel,
        onOpenEntry: @escaping (Entry.ID) -> Void,
        onAddEntry: @escaping (LocalDate) -> Void,
        onOpenRecurring: @escaping (Recurring.ID) -> Void,
        onChangeEntries: @escaping ([Entry.ID], EntryBatchChange) -> Void,
        onDeleteEntries: @escaping ([Entry.ID]) -> Void,
        onDeleteAdjustment: @escaping (Deletion) -> Void = { _ in }
    ) {
        self.model = model
        self.onOpenEntry = onOpenEntry
        self.onAddEntry = onAddEntry
        self.onOpenRecurring = onOpenRecurring
        self.onChangeEntries = onChangeEntries
        self.onDeleteEntries = onDeleteEntries
        self.onDeleteAdjustment = onDeleteAdjustment
    }

    public var body: some View {
        PageSlideReader { slide in
            screen(slide)
        }
    }
}

extension RecordsView {
    struct Layout {
        var markAnchor: CGRect = .zero
        var calendarWidth: CGFloat = 0
        var stampPulse: Double = 0
    }

    struct DayCardID: Hashable {
        let date: LocalDate
        let isSelecting: Bool
    }
}

extension RecordsView {
    static let listWidth: CGFloat = 720
    static let wideCalendarWidth: CGFloat = 560

    var selection: Set<Entry.ID>? {
        model.state.fields.selection
    }

    var isCalendarWide: Bool {
        layout.calendarWidth >= Self.wideCalendarWidth
    }

    var recordAction: (() -> Void)? {
        guard model.state.fields.filter.isEmpty else {
            return nil
        }

        let date = model.output.isCurrentMonth ? model.input.today : model.output.period.lowerBound

        return {
            onAddEntry(date)
        }
    }

    var filteredEmpty: some View {
        EmptyPlaceholder(
            systemImage: "line.3.horizontal.decrease",
            text: "絞り込みに合う記録はありません"
        ) {
            RecordsFilterClearButton {
                clearFilter()
            }
        }
    }

    @ViewBuilder
    func sheetContent(_ sheet: RecordsModel.Panel) -> some View {
        switch sheet {
        case .markMenu:
            EmptyView()

        case let .stamp(date):
            RecordsStampSheet(
                isAdding: Bindable(model.state).presented.adding[.mark],
                date: date,
                choices: model.output.stampChoices,
                current: model.output.stampIcon(on: date),
                editModel: model.stampEditModel
            ) { icon in
                layout.stampPulse += 1

                model.perform {
                    await $0.stamp(icon, on: date)
                }
            } onRemove: {
                model.perform {
                    await $0.removeStamp(on: date)
                }
            }

        case let .reward(date):
            RecordsRewardSheet(model: model, date: date)

        case let .batch(target):
            RecordsBatchSheet(
                model: model,
                target: target,
                count: selection?.count ?? 0
            ) { change in
                onChangeEntries(Array(selection ?? []), change)
                finishSelecting()
            }

        case .filter:
            RecordsFilterSheet(model: model)

        case let .adjustment(row):
            RecordsAdjustmentSheet(row: row) {
                model.perform {
                    await $0.deleteAdjustment(row.id)
                }
            }
        }
    }

    func openSearch() {
        withAnimation(.snappy) {
            model.openSearch()
        }

        isSearchFocused = true
    }

    func clearFilter() {
        withAnimation(.snappy) {
            model.clearFilter()
        }
    }
}

private extension RecordsView {
    @ViewBuilder
    var markMenuOverlay: some View {
        if let date = model.state.markMenuDate {
            RecordsMarkMenu(anchor: layout.markAnchor) {
                withAnimation(.snappy(duration: 0.2)) {
                    model.present(.stamp(date))
                }
            } onReward: {
                withAnimation(.snappy(duration: 0.2)) {
                    model.present(.reward(date))
                }
            } onClose: {
                closeMarkMenu()
            }
            .transition(.opacity)
        }
    }

    func screen(_ slide: PageSlideProxy) -> some View {
        scrollContent(slide)
            .contentShape(.rect)
            .onPageSwipe(following: slide, isEnabled: canSwipeMonth) { direction in
                moveMonth(direction, with: slide)
            }
            .scrollDismissesKeyboard(.interactively)
            .errorBanner(model.state.notices.error)
            .safeAreaInset(edge: .bottom) {
                if let selection {
                    selectionBar(selection)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .confirmation(
                isPresented: Bindable(model.state).presented.prompt[.delete],
                systemImage: "trash",
                title: "\(model.output.pendingDeleteCount) 件の記録を削除しますか",
                message: deleteUndoMessage,
                keepTitle: "やめる",
                confirmTitle: "削除する"
            ) {
                model.confirmDelete { ids in
                    onDeleteEntries(ids)
                    finishSelecting()
                }
            }
            .onOutcome(model.state.outcome) { deletion in
                onDeleteAdjustment(deletion)
            }
            .onChange(of: model.input.layout) {
                finishSelecting()
            }
            .onChange(of: model.state.cursor.month) {
                finishSelecting()
            }
            .onChange(of: model.state.fields.isSearching) {
                finishSelecting()
            }
            .haptic(.selection, trigger: model.state.cursor.month)
            .haptic(.selection, trigger: model.state.fields.selectedDate)
            .sheet(item: Bindable(model.state).presented.panel.sheet) { sheet in
                sheetContent(sheet)
            }
            .overlay {
                markMenuOverlay
            }
            .onDisappear {
                model.closeMarkMenu()
            }
            .haptic(.success, trigger: layout.stampPulse)
            .backdrop()
    }
}

private extension RecordsView {
    var deleteUndoMessage: String {
        let seconds = EntryNoticeModel.Notice.batchSeconds
        return "削除してから \(seconds) 秒間は「取り消す」で戻せます"
    }
}
