import Core

@MainActor
protocol EditHidingSource<Saved>: EditFlowSource {
    associatedtype Input: EditHidingInput

    var input: Input { get }
    var dependencies: ScreenParts { get }
}

extension EditHidingSource {
    func storeHidden(_ isHidden: Bool) async throws {
        guard let editingId = input.editingId else {
            return
        }

        try await dependencies.database.setHidden(
            editingId,
            isHidden: isHidden,
            at: dependencies.clock.now
        )

        input.isHidden = isHidden
    }
}
