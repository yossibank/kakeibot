import Core
import Foundation
import GRDB

public struct SettingKey<Value: Sendable>: Sendable {
    public let defaultValue: Value

    let read: @Sendable (Database) throws -> Value
    let write: @Sendable (Value, Database) throws -> Void
}

public extension SettingKey where Value == ThemeChoice {
    static var theme: Self {
        Self(
            .themeId,
            default: .system,
            decode: { ThemeChoice($0) },
            encode: { $0.text }
        )
    }
}

public extension SettingKey where Value == ThemeCorner {
    static var cornerStyle: Self {
        Self(.cornerStyle, default: .standard)
    }
}

public extension SettingKey where Value == ThemeFont {
    static var fontStyle: Self {
        Self(.fontStyle, default: .mincho)
    }

    static var textFontStyle: Self {
        Self(.textFontStyle, default: .gothic)
    }
}

public extension SettingKey where Value == ThemeTextSize {
    static var textSize: Self {
        Self(.textSize, default: .standard)
    }
}

public extension SettingKey where Value == ThemeRowSpacing {
    static var rowSpacing: Self {
        Self(.rowSpacing, default: .standard)
    }
}

public extension SettingKey where Value == ThemeStampShape {
    static var stampShape: Self {
        Self(.stampShape, default: .circle)
    }
}

public extension SettingKey where Value == ThemeBackdrop {
    static var backdrop: Self {
        Self(
            .backdrop,
            default: .plain,
            decode: { text in
                ThemeBackdrop(rawValue: text) ?? (text == "washi" ? .ruled : nil)
            },
            encode: { $0.rawValue }
        )
    }
}

public extension SettingKey where Value == MonthStartDay {
    static var monthStartDay: Self {
        let day = Self(
            .monthStartDay,
            default: .first,
            decode: { Int($0).flatMap { MonthStartDay($0) } },
            encode: { String($0.day) }
        )

        let shift = SettingKey<HolidayShift>.monthStartShift

        return Self(
            defaultValue: day.defaultValue,
            read: { db in
                let startDay = try day.read(db)
                let holidayShift = try shift.read(db)
                return startDay.shifted(by: holidayShift)
            },
            write: { startDay, db in
                try day.write(startDay, db)
                try shift.write(startDay.shift, db)
            }
        )
    }
}

public extension SettingKey where Value == YearMonth? {
    static var budgetCarryoverFrom: Self {
        Self(optional: .budgetCarryoverFrom)
    }
}

public extension SettingKey where Value == Weekday {
    static var weekStart: Self {
        Self(.weekStart, default: .sunday)
    }
}

public extension SettingKey where Value == ReminderTime? {
    static var reminderTime: Self {
        Self(optional: .reminderTime)
    }
}

public extension SettingKey where Value == LaunchScreen {
    static var launchScreen: Self {
        Self(.launchScreen, default: .home)
    }
}

extension SettingKey {
    init(
        _ key: Setting.Key,
        default defaultValue: Value,
        decode: @escaping @Sendable (String) -> Value?,
        encode: @escaping @Sendable (Value) -> String?
    ) {
        self.defaultValue = defaultValue

        self.read = { db in
            let setting = try Setting.fetchOne(db, key: key)
            return setting.flatMap { decode($0.value) } ?? defaultValue
        }

        self.write = { value, db in
            guard let text = encode(value) else {
                _ = try Setting.deleteOne(db, key: key)
                return
            }

            let setting = Setting(key: key, value: text)

            try setting.save(db)
        }
    }

    init<Wrapped: LosslessStringConvertible>(optional key: Setting.Key) where Value == Wrapped? {
        self.init(
            key,
            default: nil,
            decode: { Wrapped($0) },
            encode: { $0?.description }
        )
    }

    init<Element: RawRepresentable<String> & Hashable>(
        set key: Setting.Key
    ) where Value == Set<Element> {
        self.init(
            key,
            default: [],
            decode: { text in
                let elements = text.split(separator: ",").compactMap { name in
                    Element(rawValue: String(name))
                }

                return Set(elements)
            },
            encode: { elements in
                let names = elements.map(\.rawValue).sorted()
                return names.isEmpty ? nil : names.joined(separator: ",")
            }
        )
    }
}

extension SettingKey where Value: RawRepresentable, Value.RawValue == String {
    init(
        _ key: Setting.Key,
        default defaultValue: Value
    ) {
        self.init(
            key,
            default: defaultValue,
            decode: { Value(rawValue: $0) },
            encode: { $0.rawValue }
        )
    }
}

extension SettingKey where Value == Bool {
    init(flag key: Setting.Key) {
        self.init(
            key,
            default: false,
            decode: { $0 == "true" },
            encode: { $0 ? "true" : nil }
        )
    }

    init(switch key: Setting.Key) {
        self.init(
            key,
            default: true,
            decode: { $0 != "false" },
            encode: { $0 ? nil : "false" }
        )
    }
}

private extension SettingKey where Value == HolidayShift {
    static var monthStartShift: Self {
        Self(
            .monthStartShift,
            default: .none,
            decode: { HolidayShift(rawValue: $0) },
            encode: { $0 == .none ? nil : $0.rawValue }
        )
    }
}

extension Setting.Key {
    static let deviceOnly = Set(allCases.filter(\.isDeviceOnly).map(\.rawValue))
    static let exported = allCases.filter(\.isExported).map(\.rawValue)

    var isDeviceOnly: Bool {
        switch self {
        case .onboardingCompleted, .setupCardClosed, .entryOpened, .settingsOpened: true
        case .closedHints, .closedHiddenLists, .recentSearches, .widgetEntry: true
        default: false
        }
    }

    var isExported: Bool {
        self != .backupExportedAt
    }
}
