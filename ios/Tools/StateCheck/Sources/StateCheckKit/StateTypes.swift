public enum StateTypes {
    public static let wrappers: Set = ["Optional", "Array", "Set"]
    public static let notices: Set = ["ErrorNotice", "UndoNotice", "TimedNotice"]
    public static let submodels: Set = ["AmountCalculator"]
    public static let handles: Set = ["Task", "Job"]
    public static let sharedStates: Set = ["ErrorNoticeState", "SettingsBoardMovingState"]
    public static let openFrames: Set = ["fields", "presented"]
    public static let stateProtocols: Set = ["SettingsBoardState"]

    public static let bare: Set = [
        "Bool", "Int", "Int8", "Int16", "Int32", "Int64", "UInt", "Double", "Float", "CGFloat",
        "Decimal",
        "String", "Substring", "Character", "Date", "LocalDate", "YearMonth", "TimeInterval",
        "UUID",
        "ID", "Identifier",
        "Dictionary"
    ]

    public static let marks: Set = [
        "isRefreshing", "isStarting", "isStopping", "isRunning", "isWorking", "isSaving",
        "isSending",
        "isRequesting", "isPending"
    ]

    public static let frames: [String: Set<String>] = [
        "fields": ["Fields"],
        "presented": ["Presented", "SettingsBoardShown"],
        "notices": ["Notices", "SettingsBoardNotices"],
        "task": ["ModelTask"],
        "outcome": ["ScreenOutcome"],
        "submodels": ["Submodels"]
    ]

    public static let sharedBehaviors: Set = [
        "ObservationRound",
        "ForegroundReturn",
        "Derived",
        "DerivedTable"
    ]
}
