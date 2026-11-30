import Foundation

public struct Icon: Hashable, Identifiable, Sendable {
    public let id: ID

    public var emoji: String?
    public var text: String?
    public var glyph: Glyph?
    public var color: String
    public var createdAt: Date
    public var updatedAt: Date

    public init(
        id: ID = ID(),
        emoji: String?,
        text: String?,
        glyph: Glyph? = nil,
        color: String,
        createdAt: Date,
        updatedAt: Date
    ) {
        self.id = id
        self.emoji = emoji
        self.text = text
        self.glyph = glyph
        self.color = color
        self.createdAt = createdAt
        self.updatedAt = updatedAt
    }
}

public extension Icon {
    typealias ID = Identifier<Icon>

    enum Mark: Hashable, Sendable {
        case glyph(Glyph)
        case emoji(String)
        case text(String)

        public init(_ icon: Icon) {
            let emoji = icon.emoji ?? ""

            if let glyph = icon.glyph {
                self = .glyph(glyph)
            } else if !emoji.isEmpty {
                self = .emoji(emoji)
            } else {
                self = .text(icon.text ?? "")
            }
        }
    }
}

public extension Icon {
    var mark: Mark {
        Mark(self)
    }
}

extension Icon: Codable {
    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)

        try container.encode(id, forKey: .id)
        try container.encodeOrNull(emoji, forKey: .emoji)
        try container.encodeOrNull(text, forKey: .text)
        try container.encodeOrNull(glyph, forKey: .glyph)
        try container.encode(color, forKey: .color)
        try container.encode(createdAt, forKey: .createdAt)
        try container.encode(updatedAt, forKey: .updatedAt)
    }
}
