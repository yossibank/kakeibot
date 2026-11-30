import Core
import Foundation
import Observation

public extension EntryVoiceFlow {
    @MainActor
    @Observable
    final class Input {
        public internal(set) var isAvailable = false
        public internal(set) var transcript = EntryVoiceTranscript()
        public internal(set) var preview: VoiceReading?
        public internal(set) var levels = EntryVoiceFlow.quietLevels

        public let silenceDuration: TimeInterval

        init(silenceDuration: TimeInterval) {
            self.silenceDuration = silenceDuration
        }
    }
}
