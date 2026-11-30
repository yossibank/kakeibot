import Core
import Foundation
import Observation
import Store

public extension OnboardingModel {
    @MainActor
    final class Output {
        let state: State

        init(state: State) {
            self.state = state
        }
    }
}

public extension OnboardingModel.Output {
    var pages: [OnboardingModel.Page] {
        state.fields.route?.pages ?? [.welcome]
    }

    var stepPages: [OnboardingModel.Page] {
        pages.filter { $0 != .welcome }
    }

    var isFirstPage: Bool {
        state.presented.page == .welcome
    }

    var isLastPage: Bool {
        state.presented.page == pages.last
    }

    var nextTitle: String {
        isLastPage ? "はじめる" : "次へ"
    }
}
