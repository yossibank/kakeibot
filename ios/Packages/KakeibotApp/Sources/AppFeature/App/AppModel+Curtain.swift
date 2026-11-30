import CloudKit
import Core
import Features
import Foundation
import Notifications
import Observation
import OSLog
import SwiftUI
import WidgetKit

extension AppModel {
    func finishSweep() {
        guard !state.reveal.hasSwept else {
            return
        }

        state.reveal.finishSweep()
    }

    func leaveCurtain() {
        guard state.reveal.curtain == .covering else {
            return
        }

        state.reveal.leaveCurtain()
    }

    func finishCurtain() {
        guard state.reveal.curtain != .finished else {
            return
        }

        state.reveal.finishCurtain()
    }

    func markHomeLoaded() {
        guard !state.reveal.isHomeLoaded else {
            return
        }

        state.reveal.markHomeLoaded()
    }
}
