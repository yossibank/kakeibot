import Core
import Foundation
import Observation
import Store

extension RecurringEditModel {
    @MainActor
    struct Source {
        let state: State
        let input: Input
        let output: Output
        let dependencies: ScreenParts

        init(
            state: State,
            input: Input,
            output: Output,
            parts: ScreenParts
        ) {
            self.state = state
            self.input = input
            self.output = output
            self.dependencies = parts
        }
    }
}

extension RecurringEditModel.Source {
    func save(permission: NotificationPermission) async -> Void? {
        if let text = output.problemMessage {
            state.notices.error.show(text)
            return nil
        }

        do {
            try await dependencies.database.saveRecurring(
                output.draft,
                editing: input.editingId,
                today: input.today,
                at: dependencies.clock.now
            )

            await requestPermissionIfReminding(permission)

            return ()
        } catch {
            state.notices.error.show(SettingsEditMessage.saveFailed, for: error)
            return nil
        }
    }
}

private extension RecurringEditModel.Source {
    func requestPermissionIfReminding(_ permission: NotificationPermission) async {
        guard state.fields.schedule.remindDaysBefore != nil else {
            return
        }

        await permission.requestIfUndecided()
    }
}

extension RecurringEditModel.Source: EditFlowSource {
    var isEditing: Bool {
        output.isEditing
    }

    var isChanged: Bool {
        input.baseline.map { $0 != output.draft } ?? false
    }

    var problem: String? {
        output.problemMessage
    }

    var isHidden: Bool {
        input.isHidden
    }

    func store() async -> Void? {
        await save(permission: input.permission)
    }

    func storeHidden(_ isHidden: Bool) async throws {
        guard let editingId = input.editingId else {
            return
        }

        try await dependencies.database.setRecurringHidden(
            editingId,
            isHidden: isHidden,
            today: input.today,
            at: dependencies.clock.now
        )

        input.isHidden = isHidden
    }

    func remove() async throws -> Deletion? {
        guard let editingId = input.editingId else {
            return nil
        }

        return try await dependencies.database.deleteRecurring(
            editingId,
            at: dependencies.clock.now
        )
    }

    func deleteFailedMessage(for _: any Error) -> String {
        SettingsEditMessage.saveFailed
    }
}
