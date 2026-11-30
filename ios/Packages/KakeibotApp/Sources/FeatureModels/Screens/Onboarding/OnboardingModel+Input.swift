import Core
import Foundation
import Observation
import Store

public extension OnboardingModel {
    @MainActor
    @Observable
    final class Input {
        public internal(set) var weekStart: Weekday = .sunday
    }
}
