import Core
import Foundation
import Observation
import Store

@MainActor
@Observable
public final class TemplateListModel {
    public let state: State
    public let input: Input
    public let output: Output
    public let dependencies: ScreenParts

    public init(
        parts: ScreenParts,
        type: Entry.Kind = .expense
    ) {
        let state = State(type: type, wait: parts.wait)
        let input = Input()

        self.state = state
        self.input = input
        self.output = Output(input: input, state: state)
        self.dependencies = parts
    }
}

public extension TemplateListModel {
    func load() async {
        do {
            input.snapshot = try await read()
            input.list = try await dependencies.database.entryList()
        } catch {
            state.notices.error.show(Self.loadFailedMessage)
        }
    }

    func observe() async {
        await observeAll([
            {
                await self.observe(self.updates(), into: \.input.snapshot)
            },
            {
                await self.observe(
                    self.dependencies.database.entryListUpdates(),
                    into: \.input.list
                )
            }
        ])
    }
}

extension TemplateListModel: SettingsBoardListModel {
    public typealias Item = EntryTemplate

    public static let loadFailedMessage = "テンプレートを読めませんでした"

    public func read() async throws -> [EntryTemplate] {
        try await dependencies.database.templates(includingHidden: true)
    }

    public func updates() -> some AsyncSequence<[EntryTemplate], any Error> {
        dependencies.database.templateUpdates(includingHidden: true)
    }
}

extension TemplateListModel: SettingsBoardModel {
    public func reload() async {
        do {
            input.snapshot = try await read()
        } catch {
            state.notices.error.show(Self.loadFailedMessage)
        }
    }

    public func saveOrder(_ ids: [EntryTemplate.ID]) async throws {
        let others = (input.snapshot ?? []).map(\.id).filter { !ids.contains($0) }
        let ordered = ids + others
        try await dependencies.database.reorder(ordered, at: dependencies.clock.now)
    }

    public func remove(_ id: EntryTemplate.ID) async throws -> Deletion {
        try await dependencies.database.deleteTemplate(id)
    }
}
