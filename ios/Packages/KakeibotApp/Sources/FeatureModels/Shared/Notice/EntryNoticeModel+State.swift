import Core
import Foundation
import Observation
import Store

public extension EntryNoticeModel {
    enum Notice: Hashable, Sendable {
        case changed(EntryChange)
        case batch(EntryBatch)
        case undone
        case failed(String)
    }

    @MainActor
    struct Notices {
        let entry: UndoNotice<Notice>

        init(wait: ScreenWait) {
            self.entry = UndoNotice(wait: wait)
        }
    }

    @MainActor
    @Observable
    final class State {
        let notices: Notices

        init(wait: ScreenWait) {
            self.notices = Notices(wait: wait)
        }
    }
}

public extension EntryNoticeModel.State {
    var notice: EntryNoticeModel.Notice? {
        notices.entry.current
    }

    var id: Int? {
        notices.entry.id
    }
}

extension EntryNoticeModel.State {
    func show(_ notice: EntryNoticeModel.Notice) {
        notices.entry.show(notice, duration: .seconds(notice.seconds))
    }

    func clear() {
        notices.entry.dismiss()
    }
}

public extension EntryNoticeModel.Notice {
    static let batchSeconds = 8

    var message: String {
        switch self {
        case let .changed(change): change.message
        case let .batch(batch): batch.message
        case .undone: "取り消しました"
        case let .failed(message): message
        }
    }

    var seconds: Int {
        switch self {
        case .changed, .failed: 4
        case .batch: Self.batchSeconds
        case .undone: 2
        }
    }

    var dismissesOnTap: Bool {
        switch self {
        case let .changed(change): !change.isDeletion
        case .batch: false
        case .undone, .failed: true
        }
    }
}
