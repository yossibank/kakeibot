import Core
import Foundation
import Observation
import Store

public extension BackupModel {
    enum Dialog: Hashable, Sendable {
        case exporter
        case importer
        case restore
    }

    struct Presented: ScreenEditable {
        public var dialog = Shown<Dialog>()

        public internal(set) var file: BackupModel.BackupFile?
        public internal(set) var pending: ExportV1?
        public internal(set) var pressed: Row?
    }

    @MainActor
    struct Notices: ScreenNotices {
        public let error: ErrorNotice

        public internal(set) var done: Done?

        init(wait: ScreenWait) {
            self.error = ErrorNotice(wait: wait)
        }
    }

    enum Done: Hashable, Sendable {
        case exported
        case restored
    }

    enum Row: Equatable, Sendable {
        case export(FileKind)
        case importFile
        case previous(Previous)
    }

    @MainActor
    @Observable
    final class State: NoticesHolding {
        public var presented = Presented()

        public internal(set) var notices: Notices

        public let task = ModelTask()

        init(wait: ScreenWait) {
            self.notices = Notices(wait: wait)
        }
    }

    struct BackupFile: Equatable, Sendable {
        public let kind: FileKind
        public let data: Data
        public let name: String
    }

    enum FileKind: String, Sendable {
        case json
        case csv
    }
}

public extension BackupModel.Done {
    var message: String {
        switch self {
        case .exported: "書き出しました"
        case .restored: "読み込みました"
        }
    }
}

public extension BackupModel.State {
    var doneMessage: String? {
        notices.done?.message
    }
}

extension BackupModel.State {
    func press(_ row: BackupModel.Row) {
        if presented.pressed != row {
            presented.pressed = row
        }
    }

    func finishWorking() {
        if presented.pressed != nil {
            presented.pressed = nil
        }
    }
}
