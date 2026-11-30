import Core
import Observation
import Store

public extension SetupModel {
    @MainActor
    final class Output {
        let input: Input

        init(input: Input) {
            self.input = input
        }
    }
}

public extension SetupModel.Output {
    var cardItems: [SetupItem] {
        guard let progress = input.progress else {
            return []
        }

        return SetupItem.home.filter { !$0.isDone(in: progress) }
    }

    var isCardClosed: Bool {
        input.cardClosed ?? true
    }

    var seenNewsVersion: String? {
        input.seenNews.value ?? nil
    }

    var isLoaded: Bool {
        input.progress != nil && input.cardClosed != nil
    }

    var showsCard: Bool {
        !isCardClosed && !cardItems.isEmpty
    }

    var themeTitle: String {
        input.theme.title(in: input.customThemes)
    }

    var hasUnreadNews: Bool {
        input.seenNews.isLoaded && AppVersion.isNewer(
            input.newsVersion,
            than: seenNewsVersion
        )
    }

    func isDone(_ item: SetupItem) -> Bool {
        input.progress.map(item.isDone) ?? false
    }
}
