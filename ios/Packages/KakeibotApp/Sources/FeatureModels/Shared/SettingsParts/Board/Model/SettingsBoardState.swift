import Observation

@MainActor
public protocol SettingsBoardState: NoticesHolding, Observable
    where Notices == SettingsBoardNotices<ID> {
    associatedtype ID: Hashable & Sendable
    associatedtype Destination: Hashable & Sendable
    associatedtype Fields: SettingsBoardFields where Fields.ID == ID

    var fields: Fields { get set }
    var presented: SettingsBoardShown<ID, Destination> { get set }
}
