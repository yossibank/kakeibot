import Core
import Observation
import Store

public extension ThemeStyleModel {
    enum FontOffer: Hashable, Sendable {
        case display(ThemeFont)
        case text(ThemeFont)
    }

    struct Presented: Equatable, Sendable {
        public internal(set) var fontOffer: FontOffer?
        public internal(set) var preview: ThemeStyle?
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
        public internal(set) var presented = Presented()

        public let notices: Notices

        init(wait: ScreenWait) {
            self.notices = Notices(wait: wait)
        }
    }
}

public extension ThemeStyleModel.FontOffer {
    var feature: String {
        "\(font.title)の字体"
    }

    var font: ThemeFont {
        switch self {
        case let .display(font), let .text(font): font
        }
    }
}
