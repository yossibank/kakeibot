import Core
import DesignSystem
import FeatureModels
import SwiftUI

extension ReviewView {
    struct PressButtonStyle: ButtonStyle {
        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .scaleEffect(configuration.isPressed ? 0.98 : 1)
                .brightness(configuration.isPressed ? -0.06 : 0)
                .animation(.snappy(duration: 0.15), value: configuration.isPressed)
        }
    }
}

extension ReviewView {
    var analysisBanner: some View {
        Button {
            if report.output.hasNewReport {
                model.move(by: -1)
            }

            model.state.presented.sheet.show(.analysis)
        } label: {
            HStack(spacing: Spacing.m) {
                Image(systemName: bannerSymbol)
                    .sansFont(.callout, weight: .semibold)
                    .foregroundStyle(Palette.accent)
                    .frame(width: 40, height: 40)
                    .background(
                        Palette.lit.opacity(.subtle),
                        in: .rect(cornerRadius: ReviewReportRadius.block)
                    )

                bannerText

                Spacer(minLength: 8)

                if report.output.hasNewReport {
                    Text("NEW")
                        .sansFont(.caption2, weight: .bold)
                        .tracking(1)
                        .foregroundStyle(Palette.backgroundBottom)
                        .padding(.horizontal, Spacing.s)
                        .padding(.vertical, Spacing.xs)
                        .background(Palette.gold, in: Capsule())
                        .fixedSize()
                        .transition(.scale.combined(with: .opacity))
                }

                DisclosureMark(.band)
                    .foregroundStyle(Palette.accent)
            }
            .padding(.vertical, Spacing.s)
            .padding(.leading, Spacing.s)
            .padding(.trailing, Spacing.l)
            .background(Palette.card, in: .rect(cornerRadius: ReviewReportRadius.card))
            .overlay {
                RoundedRectangle(cornerRadius: ReviewReportRadius.card)
                    .strokeBorder(Palette.accent.opacity(.muted))
            }
            .shadow(color: Palette.accent.opacity(.subtle), radius: 12, y: 6)
            .animation(.smooth, value: report.output.hasNewReport)
            .contentShape(.rect)
        }
        .buttonStyle(PressButtonStyle())
    }

    func analysisSheet(_ slide: PageSlideProxy) -> some View {
        VStack(spacing: Spacing.m) {
            SheetHeader {
                model.state.presented.sheet.closeAll()
            } title: {
                Text("ふりかえり")
                    .displayFont(.callout)
                    .foregroundStyle(Palette.accent)
            }
            .padding(.horizontal, Spacing.xl)

            PeriodStepper(
                title: periodTitle,
                subtitle: analysisNote,
                currentTitle: model.output.isCurrentPeriod ? nil : currentPeriodTitle,
                transition: periodTextTransition,
                canMoveForward: model.output.canMoveForward,
                onMove: { count in
                    move(by: count, with: slide)
                },
                onCurrent: {
                    moveToCurrentPeriod(with: slide)
                }
            )
            .padding(.horizontal, Spacing.l)

            ScrollView {
                sheetContent(slide)
                    .padding(.horizontal, Spacing.l)
                    .padding(.bottom, Spacing.xxl)
                    .pageSlide(slide, page: model.output.period)
            }
            .scrollIndicators(.hidden)
            .id(model.output.period.commentKey)
            .onPageSwipe(following: slide, canMove: canMove) { direction in
                move(direction, with: slide)
            }
        }
        .padding(.top, Spacing.xl)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .task(id: model.output.period.commentKey) {
            await report.loadGoals()
        }
        .task(id: report.output.reasonTrigger) {
            await report.refreshReason()
        }
        .task(id: report.output.noteTrigger) {
            await report.refreshNotes()
        }
        .sheet(item: Bindable(model.state).presented.analysisShare.item) { share in
            shareSheet(share)
        }
        .errorBanner(report.state.notices.error)
        .backdrop()
        .presentationSizing(.tallForm)
    }
}

private extension ReviewView {
    var bannerText: some View {
        VStack(alignment: .leading, spacing: Spacing.xxs) {
            Text(bannerLabel)
                .textFont(.caption2, weight: .bold)
                .tracking(2)
                .foregroundStyle(Palette.accent)

            ViewThatFits(in: .horizontal) {
                Text(bannerTitles.long)
                    .lineLimit(1)

                Text(bannerTitles.short)
                    .lineLimit(1)

                Text(bannerTitles.shortest)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .displayFont(.subheadline, weight: .bold)
            .foregroundStyle(Palette.text)
            .contentTransition(periodTextTransition)
        }
    }

    func sheetContent(_ slide: PageSlideProxy) -> some View {
        VStack(spacing: Spacing.m) {
            if let card = report.output.yearSummary {
                ReviewYearShareCard(
                    card: card,
                    isPreparing: report.state.task.isRunning,
                    onShare: share
                )
            }

            reportContent(slide)
        }
    }

    @ViewBuilder
    func reportContent(_ slide: PageSlideProxy) -> some View {
        if model.output.isCurrentPeriod {
            progressView(slide)
        } else {
            ReviewClosingView(
                content: report.output.closingContent,
                goals: report.output.closingGoals,
                notes: report.output.closingNotes,
                name: analysisName,
                previousName: model.output.period.previous.displayName,
                unit: model.input.scale.unitName,
                onOpenGoal: { item in
                    model.state.presented.analysisShare.item = model.output.goalShare(of: item)
                },
                onOpenWhy: { row, why in
                    model.state.presented.analysisShare.item = model.output.whyShare(
                        of: row,
                        why: why
                    )
                }
            )
            .task(id: model.output.period) {
                await report.markSeen()
            }
        }
    }

    func progressView(_ slide: PageSlideProxy) -> some View {
        let period = model.output.period
        let closingDate = period.range.upperBound.adding(days: 1)
        let previousTitle = "\(period.previous.displayName)のふりかえりを見る"
        let daysLeft = model.input.today.days(until: closingDate)

        return ReviewProgressView(
            pace: model.output.pace,
            year: model.output.yearProgress,
            unit: model.input.scale.unitName,
            currentName: currentName,
            goals: report.output.goalItems,
            closingTitle: "\(analysisName)のふりかえり",
            closingDate: closingDate,
            closingDaysLeft: daysLeft,
            nextGoalTitle: "\(period.adding(1).displayName)の一手",
            previousTitle: previousTitle,
            onOpenPrevious: {
                move(by: -1, with: slide)
            },
            onOpenMonth: { month in
                model.state.presented.analysisShare.item = model.output.monthShare(of: month)
            }
        )
    }
}

private extension ReviewView {
    var bannerSymbol: String {
        model.output.isCurrentPeriod && !report.output.hasNewReport
            ? "chart.bar.xaxis"
            : "envelope.open"
    }

    var bannerLabel: String {
        model.output.isCurrentPeriod && !report.output.hasNewReport
            ? "途中経過"
            : "締めのレポート"
    }

    var bannerTitles: (long: String, short: String, shortest: String) {
        if report.output.hasNewReport {
            let name = model.output.period.previous.displayName
            return ("\(name)のレポートが届きました", "\(name)の分が届きました", "\(name)の分")
        }

        let topic = model.output.isCurrentPeriod ? "途中経過" : "レポート"
        let short = "\(analysisName)の\(topic)"

        return ("\(short)を見る", short, short)
    }

    var analysisName: String {
        let month = model.output.period.range.upperBound.yearMonth

        return switch model.input.scale {
        case .week: currentName
        case .month: "\(month.month)月"
        case .year: "\(String(month.year))年"
        }
    }

    var analysisNote: String {
        let span = Self.span(of: model.output.elapsedRange, separator: "〜")
        let count = model.output.entryCount(in: model.output.period.range)
        return "\(span)・\(count) 件の記録"
    }

    var currentName: String {
        let isCurrent = model.output.period.range.contains(model.input.today)

        return switch model.input.scale {
        case .week: isCurrent ? "今週" : "この週"
        case .month: isCurrent ? "今月" : "この月"
        case .year: isCurrent ? "今年" : "この年"
        }
    }

    static func span(
        of range: ClosedRange<LocalDate>,
        separator: String
    ) -> String {
        let start = range.lowerBound
        let end = range.upperBound
        return "\(start.monthDayText)\(separator)\(end.monthDayText)"
    }

    func share(
        _ image: ReviewYearImage,
        from button: CGRect
    ) {
        report.perform {
            await $0.shareYear {
                try await ReviewYearShareSheet.present(image, from: button)
            }
        }
    }
}
