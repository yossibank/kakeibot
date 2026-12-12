import Core
import Foundation

public extension EntryModel {
    struct VoiceFilled: Equatable, Sendable {
        var walletId: Wallet.ID?
        var date: LocalDate?
        var memo: String?
    }

    struct VoiceUndo: Equatable {
        let calculator: AmountCalculator
        let date: LocalDate
        let categoryId: EntryCategory.ID?
        let tagId: EntryTag.ID?
        let walletId: Wallet.ID?
        let billMonth: YearMonth?
        let memo: String
    }
}

public extension EntryModel {
    @discardableResult
    func apply(_ reading: VoiceReading) -> VoiceUndo {
        let undo = VoiceUndo(
            calculator: state.keypad.calculator,
            date: state.payment.date,
            categoryId: state.category.id,
            tagId: state.category.tagId,
            walletId: state.payment.walletId,
            billMonth: state.payment.billMonth,
            memo: state.fields.memo
        )

        if let amount = reading.amount,
           (1...AmountCalculator.maxValue).contains(amount) {
            state.keypad.setAmount(amount)
            state.keypad.target = .amount
        }

        if let walletId = reading.walletId {
            setWallet(walletId)
        }

        if let categoryId = reading.categoryId,
           output.categories.contains(where: { $0.id == categoryId }) {
            setCategory(categoryId)
        }

        if let date = reading.date {
            setDate(date)
        }

        if let memo = reading.memo {
            state.fields.store = memo
        }

        state.fields.filled.voice = VoiceFilled(
            walletId: reading.walletId,
            date: reading.date,
            memo: reading.memo
        )

        return undo
    }

    func undo(_ undo: VoiceUndo) {
        setWallet(undo.walletId)
        setCategory(undo.categoryId)
        state.category.tagId = undo.tagId
        state.keypad.calculator = undo.calculator
        setDate(undo.date)
        state.submodels.payment.setBillMonth(undo.billMonth)
        state.fields.memo = undo.memo
        state.fields.filled.voice = nil
    }
}

public extension EntryModel.Output {
    var showsVoice: Bool {
        state.fields.type != .transfer && state.keypad.target == .amount
    }

    var isWalletFromVoice: Bool {
        state.fields.filled.voice?.walletId.map { $0 == state.payment.walletId } ?? false
    }

    var isDateFromVoice: Bool {
        state.fields.filled.voice?.date.map { $0 == state.payment.date } ?? false
    }

    var isMemoFromVoice: Bool {
        state.fields.filled.voice?.memo.map { !$0.isEmpty && $0 == state.fields.store } ?? false
    }

    var voiceHints: [String] {
        let tags = allTags
            .filter { $0.archivedAt == nil }
            .map(\.name)

        let recentMemos = input.recentMemos.prefix(EntryModel.memoSuggestionLimit)

        let memos: [String] = recentMemos.compactMap { memo in
            memo.split(whereSeparator: \.isNewline).first.map(String.init)
        }

        var names: [String] = categories.map(\.name)

        names += tags
        names += payment.wallets.map(\.name)
        names += input.allTemplates.map(\.name)
        names += memos

        return Self.distinct(names)
    }

    func voiceExamples(for text: String) -> [String] {
        let spoken = Self.voicePairs(of: text)
        let type = state.fields.type

        let entries = (input.history?.entries ?? [])
            .filter { $0.type == type }
            .sorted { $0.createdAt > $1.createdAt }

        let similar = entries
            .map { entry in
                (entry, Self.voicePairs(of: entry.memo ?? "").intersection(spoken).count)
            }
            .filter { $0.1 > 0 }
            .sorted { $0.1 > $1.1 }
            .map(\.0)

        var seen: Set<String> = []
        var examples: [String] = []

        for entry in similar + entries where examples.count < Self.voiceExampleLimit {
            guard
                let memo = entry.memo?.split(whereSeparator: \.isNewline).first.map(String.init),
                !memo.isEmpty,
                seen.insert(memo).inserted,
                let categoryId = entry.categoryId,
                let category = input.history?.categories[categoryId],
                let wallet = payment.wallets.first(where: { $0.id == entry.walletId })
            else {
                continue
            }

            examples.append("\(memo) → カテゴリ：\(category.name)、口座：\(wallet.name)")
        }

        return examples
    }

    func voiceReading(
        from text: String,
        today: LocalDate,
        choice: VoiceReading.Choice?
    ) -> VoiceReading {
        VoiceReading(
            text: text,
            today: today,
            categories: categories,
            wallets: payment.wallets,
            choice: choice
        )
    }
}

private extension EntryModel.Output {
    static let voiceExampleLimit = 8

    static func voicePairs(of text: String) -> Set<String> {
        let letters = Array(text.lowercased().filter(\.isLetter))

        guard letters.count > 1 else {
            return Set(letters.map(String.init))
        }

        return Set(zip(letters, letters.dropFirst()).map { "\($0)\($1)" })
    }

    static func distinct(_ names: [String]) -> [String] {
        var seen: Set<String> = []

        return names
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty && seen.insert($0).inserted }
    }
}
