import Core
import DesignSystem
import FeatureModels
import Features
import StoreKit
import SwiftUI

extension MainView {
    var notices: some View {
        let noticeAbove = Self.noticeAbove(hasSidebar: hasSidebar)
        let noticeBottom = Self.noticeBottom(hasSidebar: hasSidebar)

        let undo = model.state.notices.undo

        return Color.clear
            .padding(.leading, Self.noticeLeading(hasSidebar: hasSidebar))
            .entryNotice(notice, above: noticeAbove)
            .deletionNotice(undo.state.notices.deletion, bottom: noticeBottom) { deletion in
                undo.perform {
                    await $0.restore(deletion)
                }
            }
            .errorBanner(undo.state.notices.error, bottom: noticeBottom)
            .onChange(of: notice.state.notice) { _, new in
                if new != nil {
                    replaceNotices(with: .entry)
                }
            }
            .onChange(of: undo.state.notices.deletion.id) { _, new in
                if new != nil {
                    replaceNotices(with: .deletion)
                }
            }
            .onChange(of: undo.state.notices.error.count) {
                replaceNotices(with: .undoError)
            }
            .onChange(of: tabErrorCounts) {
                replaceNotices(with: .tab)
            }
    }

    func replaceNotices(with source: NoticeSource) {
        if source != .entry {
            notice.clear()
        }

        if source != .deletion {
            model.state.notices.undo.dismissDeletion()
        }

        if source != .undoError {
            model.state.notices.undo.clearError()
        }

        if source != .tab {
            model.hideTabNotices()
        }
    }
}
