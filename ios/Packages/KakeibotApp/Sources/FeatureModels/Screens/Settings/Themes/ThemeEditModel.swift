import Core
import Foundation
import Observation
import Store

@MainActor
@Observable
public final class ThemeEditModel: ScreenPerforming {
    public let state: State
    public let input: Input
    public let output: Output
    public let flow: EditFlow<Void>

    let dependencies: ScreenParts

    public init(
        parts: ScreenParts,
        editing theme: Theme?,
        base palette: ThemePalette
    ) {
        let draft = theme.map(ThemeDraft.init) ?? ThemeDraft(name: "", palette: palette)
        let state = State(draft: draft, wait: parts.wait)
        let input = Input(editingId: theme?.id, baseline: draft)

        self.state = state
        self.input = input
        self.output = Output(state: state)
        self.flow = EditFlow(source: Source(state: state, input: input, parts: parts))
        self.dependencies = parts
    }
}

extension ThemeEditModel {
    @MainActor
    struct Source {
        let state: State
        let input: Input
        let dependencies: ScreenParts

        init(
            state: State,
            input: Input,
            parts: ScreenParts
        ) {
            self.state = state
            self.input = input
            self.dependencies = parts
        }
    }
}

public extension ThemeEditModel {
    @discardableResult
    func save() async -> Void? {
        await source.store()
    }

    func rename(_ name: String) {
        state.fields.draft.name = name
    }

    func choose(
        _ hex: String,
        for slot: ThemeEditModel.Slot
    ) {
        var next = state.fields.draft

        next[keyPath: slot.keyPath] = hex

        if slot == .background,
           ThemeEditModel.isLight(next.surface) != ThemeEditModel.isLight(hex) {
            next.surface = ThemeEditModel.pairedSurface(for: hex)
        }

        for other in ThemeEditModel.Slot.allCases where !ThemeEditModel.isReadable(next, other) {
            let readable = other.swatches.first { swatch in
                var candidate = next
                candidate[keyPath: other.keyPath] = swatch
                return ThemeEditModel.isReadable(candidate, other)
            }

            if let readable {
                next[keyPath: other.keyPath] = readable
            }
        }

        state.fields.draft = next
    }
}

extension ThemeEditModel {
    var source: Source {
        Source(state: state, input: input, parts: dependencies)
    }

    static func isLight(_ hex: String) -> Bool {
        let rgb = UInt32(hex.dropFirst(), radix: 16) ?? 0
        let onBlack = ThemePalette.contrast(rgb, 0x000000)
        let onWhite = ThemePalette.contrast(rgb, 0xFFFFFF)
        return onBlack > onWhite
    }

    static func isReadable(
        _ draft: ThemeDraft,
        _ slot: Slot
    ) -> Bool {
        guard let palette = draft.palette else {
            return false
        }

        return slot.roles.isDisjoint(with: palette.unreadableRoles)
    }

    static func pairedSurface(for background: String) -> String {
        let backgrounds = Slot.background.swatches
        let surfaces = Slot.surface.swatches

        if let index = backgrounds.firstIndex(of: background) {
            return surfaces[index]
        }

        let isLight = isLight(background)

        return surfaces.first { Self.isLight($0) == isLight } ?? background
    }
}

extension ThemeEditModel.Source: EditFlowSource {
    var isEditing: Bool {
        input.editingId != nil
    }

    var isChanged: Bool {
        input.baseline != state.fields.draft
    }

    var problem: String? {
        state.fields.draft.problems.first?.message
    }

    func store() async -> Void? {
        do {
            let theme = try await dependencies.database.saveTheme(
                state.fields.draft,
                editing: input.editingId,
                at: dependencies.clock.now
            )

            if input.editingId == nil {
                try await dependencies.database.setSetting(.theme, to: .custom(theme.id))
            }

            return ()
        } catch {
            state.notices.error.show(SettingsEditMessage.saveFailed, for: error)
            return nil
        }
    }

    func remove() async throws -> Deletion? {
        guard let editingId = input.editingId else {
            return nil
        }

        return try await dependencies.database.deleteTheme(editingId)
    }
}
