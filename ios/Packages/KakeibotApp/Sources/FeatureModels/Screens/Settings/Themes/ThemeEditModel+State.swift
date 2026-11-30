import Core
import Foundation
import Observation
import Store

public extension ThemeEditModel {
    struct Fields: ScreenEditable {
        public internal(set) var draft: ThemeDraft
    }

    @MainActor
    struct Notices: ScreenNotices {
        public let error: ErrorNotice

        init(wait: ScreenWait) {
            self.error = ErrorNotice(wait: wait)
        }
    }

    @MainActor
    @Observable
    final class State: NoticesHolding {
        public var fields: Fields

        public let notices: Notices

        init(
            draft: ThemeDraft,
            wait: ScreenWait
        ) {
            self.notices = Notices(wait: wait)
            self.fields = Fields(draft: draft)
        }
    }

    enum Slot: CaseIterable, Sendable {
        case background
        case surface
        case text
        case subtext
        case accent
    }
}

extension ThemeEditModel.State {
    func rename(_ name: String) {
        fields.draft.name = name
    }

    func choose(
        _ hex: String,
        for slot: ThemeEditModel.Slot
    ) {
        var next = fields.draft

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

        fields.draft = next
    }
}

public extension ThemeEditModel.Slot {
    var title: String {
        switch self {
        case .background: "背景"
        case .surface: "カード"
        case .text: "文字"
        case .subtext: "補足の文字"
        case .accent: "アクセント"
        }
    }

    var roles: Set<ThemePalette.Role> {
        switch self {
        case .background, .surface: []
        case .text: [.text]
        case .subtext: [.subtext, .hint]
        case .accent: [.accent, .accentStrong]
        }
    }

    var keyPath: WritableKeyPath<ThemeDraft, String> {
        switch self {
        case .background: \.background
        case .surface: \.surface
        case .text: \.text
        case .subtext: \.subtext
        case .accent: \.accent
        }
    }

    var swatches: [String] {
        switch self {
        case .background:
            [
                "#16223D", "#1D1D20", "#143C32", "#0F3B44", "#3A1220",
                "#2C1A36", "#F8F4EB", "#FFFFFF", "#EEF4FA", "#EEF3EA",
                "#F8EEEC", "#F4E8C8", "#2A2118", "#1F2A33", "#2B2440",
                "#F1EEF8", "#EAF6F2", "#FBF0E6", "#F2F2F2", "#FDF3F6"
            ]

        case .surface:
            [
                "#141C2F", "#18181B", "#12322A", "#0E333B", "#2E0F1A",
                "#26162E", "#FFFFFF", "#F5EFE3", "#F0F5FA", "#F2F6EF",
                "#F8EEEB", "#FFF8E6", "#231B13", "#1A232B", "#241E37",
                "#F8F6FC", "#F4FBF8", "#FFF8F0", "#FAFAFA", "#FFF9FB"
            ]

        case .text:
            [
                "#EDE6D6", "#ECECEA", "#F0F5F2", "#2A2418", "#1E1E22",
                "#17233A", "#F3EAF7", "#EAF2F8", "#2E2238", "#1F2E2A"
            ]

        case .subtext:
            [
                "#8C97AE", "#9A9CA3", "#8FB0A3", "#6B6152", "#63636B",
                "#54627A", "#A99BB8", "#94A9B8", "#6E6178", "#5E6E68"
            ]

        case .accent:
            [
                "#CDAA6B", "#C9CCD2", "#D9966A", "#7FD1B9", "#E3A3A3",
                "#8A6420", "#2F5A8C", "#2F6A55", "#9C3D52", "#6E4E1C",
                "#B79BE0", "#E7C35A", "#7FB3E0", "#F2A0C0", "#5B3F8C",
                "#B4572E", "#2F7A8C", "#A8456E"
            ]
        }
    }
}
