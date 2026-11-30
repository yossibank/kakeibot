import Core
import Foundation
import Observation

public extension SettingsIconEditorModel {
    enum MarkKind: Hashable, CaseIterable, Sendable {
        case glyph
        case emoji
        case text
    }

    struct GlyphSection {
        public let title: String
        public let glyphs: [Icon.Glyph]
    }

    struct EmojiSection {
        public let title: String
        public let emojis: [String]
    }

    enum Panel: Hashable, Sendable {
        case editor
    }

    struct Fields: ScreenEditable {
        public var markKind: MarkKind = .glyph
        public var glyph: Icon.Glyph
        public var color: String

        public private(set) var emoji = ""
        public private(set) var text = ""
    }

    struct Presented: ScreenEditable {
        public var panel = Shown<Panel>()
    }

    @MainActor
    @Observable
    final class State {
        public var fields: Fields
        public var presented = Presented()

        init(fields: Fields) {
            self.fields = fields
        }
    }
}

public extension SettingsIconEditorModel.Fields {
    var mark: IconDraft.Mark {
        switch markKind {
        case .glyph: .glyph(glyph)
        case .emoji: .emoji(emoji)
        case .text: .text(text)
        }
    }

    mutating func inputEmoji(_ value: String) {
        let last = value.last { Self.isEmoji($0) }
        emoji = last.map(String.init) ?? ""
    }

    mutating func inputText(_ value: String) {
        text = String(value.prefix(IconDraft.maxTextLength))
    }

    mutating func apply(_ draft: IconDraft) {
        color = draft.color

        switch draft.mark {
        case let .glyph(glyph):
            markKind = .glyph
            self.glyph = glyph

        case let .emoji(emoji):
            markKind = .emoji
            self.emoji = emoji

        case let .text(text):
            markKind = .text
            self.text = text
        }
    }
}

private extension SettingsIconEditorModel.Fields {
    static func isEmoji(_ character: Character) -> Bool {
        let scalars = character.unicodeScalars

        guard let first = scalars.first else {
            return false
        }

        let isSequence = first.properties.isEmoji && scalars.count > 1

        return first.properties.isEmojiPresentation || isSequence
    }
}

extension SettingsIconEditorModel.GlyphSection: Identifiable {
    public var id: String {
        title
    }
}

extension SettingsIconEditorModel.EmojiSection: Identifiable {
    public var id: String {
        title
    }
}
