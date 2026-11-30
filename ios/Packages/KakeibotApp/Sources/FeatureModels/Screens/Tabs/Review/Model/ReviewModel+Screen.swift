import Core

public extension ReviewModel {
    enum Sheet: Equatable, Sendable {
        case share(Share)
        case analysis
        case stamp(StampBook.Tally)
    }

    enum Opening: Equatable, Sendable {
        case entry(Entry.ID)
        case recurring(Recurring.ID)
        case day(LocalDate)
    }
}

public extension ReviewModel {
    func choose(
        _ id: Entry.ID,
        in share: Share
    ) {
        let isRecurring = share.id == .recurring

        if isRecurring,
           let recurringId = output.recurringId(of: id) {
            state.open(afterSheet: .recurring(recurringId))
        } else {
            state.open(afterSheet: .entry(id))
        }
    }
}

public extension ReviewModel.Sheet {
    enum Key: Hashable {
        case share(ReviewModel.Share.Key)
        case analysis
        case stamp(Icon.ID)
    }
}

extension ReviewModel.State {
    func open(afterSheet opening: ReviewModel.Opening) {
        presented.pending = opening
        presented.analysisShare.closeAll()
        presented.sheet.closeAll()
    }

    func takePending() -> ReviewModel.Opening? {
        guard let pending = presented.pending else {
            return nil
        }

        presented.pending = nil

        return pending
    }
}

public extension ReviewModel {
    func open(afterSheet opening: ReviewModel.Opening) {
        state.open(afterSheet: opening)
    }

    func takePending() -> ReviewModel.Opening? {
        state.takePending()
    }
}

extension ReviewModel.Sheet: Identifiable {
    public var id: Key {
        switch self {
        case let .share(share): .share(share.id)
        case .analysis: .analysis
        case let .stamp(tally): .stamp(tally.id)
        }
    }
}
