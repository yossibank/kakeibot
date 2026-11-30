import Core
import Foundation
import Observation
import Store

public extension TemplateListModel {
    @MainActor
    final class Output: SettingsBoardOutput {
        public let state: State

        let input: Input

        init(
            input: Input,
            state: State
        ) {
            self.input = input
            self.state = state
        }
    }
}

public extension TemplateListModel.Output {
    var items: [EntryTemplate] {
        let templates = input.snapshot ?? []
        return templates.filter { $0.type == state.fields.type }
    }

    func icon(for template: EntryTemplate) -> Icon? {
        input.list?.icon(for: template)
    }

    func detail(for template: EntryTemplate) -> String {
        input.list?.detail(for: template) ?? ""
    }
}
