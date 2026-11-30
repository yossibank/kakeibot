import Store

public struct ScreenParts: Sendable {
    public let clock: ScreenClock
    public let wait: ScreenWait

    let database: AppDatabase

    public init(
        database: AppDatabase,
        clock: ScreenClock,
        wait: ScreenWait = .system
    ) {
        self.database = database
        self.clock = clock
        self.wait = wait
    }
}

public extension ScreenParts {
    static func preview() -> ScreenParts? {
        guard let database = try? AppDatabase.inMemory() else {
            return nil
        }

        let clock = ScreenClock.system

        try? database.insertDefaultsIfEmpty(at: clock.now)
        try? database.insertShelfIfEmpty(at: clock.now)

        return ScreenParts(database: database, clock: clock)
    }
}
