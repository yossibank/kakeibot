import Core
import DesignSystem
import SwiftUI

struct WhatsNewScene: View {
    @Environment(\.themeStyle.corner) private var corner

    let kind: Kind

    var body: some View {
        FeatureArtCanvas(width: Self.size, height: Self.size) {
            content
        }
        .padding(Spacing.xxs)
        .background(Palette.faint, in: .rect(cornerRadius: corner.radius(Radius.m)))
        .overlay {
            RoundedRectangle(cornerRadius: corner.radius(Radius.m))
                .stroke(Palette.hairline, lineWidth: 1)
        }
    }
}

extension WhatsNewScene {
    enum Kind: Hashable, Sendable {
        case receipt(WhatsNewReceiptScene.Step)
        case items(WhatsNewItemsScene.Step)
        case carryover(WhatsNewCarryoverScene.Step)
        case monthStart(WhatsNewMonthStartScene.Step)
        case bill(WhatsNewBillScene.Step)
        case recurring(WhatsNewRecurringScene.Step)
        case loan(WhatsNewLoanScene.Step)
        case icon(WhatsNewIconScene.Step)
        case plan(WhatsNewPlanScene.Step)
        case pager(WhatsNewPagerScene.Step)
        case wallet(WhatsNewWalletScene.Step)
        case outlook(WhatsNewOutlookScene.Step)
        case voice(WhatsNewVoiceScene.Step)
        case entry(WhatsNewEntryScene.Step)
        case pad(WhatsNewPadScene.Step)
        case upcoming(WhatsNewUpcomingScene.Step)
        case widget(WhatsNewWidgetScene.Step)
        case analysis(WhatsNewAnalysisScene.Step)
        case review(WhatsNewReviewScene.Step)
        case font(WhatsNewFontScene.Step)
        case dock(WhatsNewDockScene.Step)
        case period(WhatsNewPeriodScene.Step)
        case year(WhatsNewYearScene.Step)
        case calendar(WhatsNewCalendarScene.Step)
        case lastYear(WhatsNewLastYearScene.Step)
        case home(WhatsNewHomeScene.Step)
        case contact(WhatsNewContactScene.Step)
        case fresh(WhatsNewFreshScene.Step)
    }
}

private extension WhatsNewScene {
    @ViewBuilder
    var content: some View {
        switch kind {
        case let .receipt(step): WhatsNewReceiptScene(step: step)
        case let .items(step): WhatsNewItemsScene(step: step)
        case let .carryover(step): WhatsNewCarryoverScene(step: step)
        case let .monthStart(step): WhatsNewMonthStartScene(step: step)
        case let .bill(step): WhatsNewBillScene(step: step)
        case let .recurring(step): WhatsNewRecurringScene(step: step)
        case let .loan(step): WhatsNewLoanScene(step: step)
        case let .icon(step): WhatsNewIconScene(step: step)
        case let .plan(step): WhatsNewPlanScene(step: step)
        case let .pager(step): WhatsNewPagerScene(step: step)
        case let .wallet(step): WhatsNewWalletScene(step: step)
        case let .outlook(step): WhatsNewOutlookScene(step: step)
        case let .voice(step): WhatsNewVoiceScene(step: step)
        case let .entry(step): WhatsNewEntryScene(step: step)
        case let .pad(step): WhatsNewPadScene(step: step)
        case let .upcoming(step): WhatsNewUpcomingScene(step: step)
        case let .widget(step): WhatsNewWidgetScene(step: step)
        case let .analysis(step): WhatsNewAnalysisScene(step: step)
        case let .review(step): WhatsNewReviewScene(step: step)
        case let .font(step): WhatsNewFontScene(step: step)
        case let .dock(step): WhatsNewDockScene(step: step)
        case let .period(step): WhatsNewPeriodScene(step: step)
        case let .year(step): WhatsNewYearScene(step: step)
        case let .calendar(step): WhatsNewCalendarScene(step: step)
        case let .lastYear(step): WhatsNewLastYearScene(step: step)
        case let .home(step): WhatsNewHomeScene(step: step)
        case let .contact(step): WhatsNewContactScene(step: step)
        case let .fresh(step): WhatsNewFreshScene(step: step)
        }
    }
}

private extension WhatsNewScene {
    static let size: CGFloat = 140
}

extension View {
    func whatsNewPaper() -> some View {
        background {
            EntryReceiptShape(tooth: 6, hasTopEdge: true, hasBottomEdge: false)
                .fill(Palette.paper)
        }
        .overlay {
            EntryReceiptShape(tooth: 6, hasTopEdge: true, hasBottomEdge: false)
                .stroke(Palette.paperEdge, lineWidth: 1)
        }
        .padding(.horizontal, Spacing.xs)
    }

    func whatsNewTapped() -> some View {
        allowsHitTesting(false)
            .overlay(alignment: .bottomTrailing) {
                Image(systemName: "hand.tap.fill")
                    .font(.system(size: 26))
                    .foregroundStyle(Palette.accentStrong)
                    .shadow(color: Palette.shadow, radius: 3, y: 1)
                    .offset(x: 14, y: 26)
            }
    }
}
