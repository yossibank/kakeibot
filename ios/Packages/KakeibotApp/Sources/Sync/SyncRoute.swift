import CloudKit
import Core
import Store

struct SyncRoute: Sendable {
    let isShared: Bool
    let isSyncEnabled: Bool
    let knowsZones: Bool
    let owners: [String: String]
}

extension SyncRoute {
    struct Finish: Equatable {
        let finished: [SyncChange]
        let staleDeletions: [SyncRecordID]
    }

    enum Retry: Equatable {
        case resolveConflict
        case saveZoneAgain
        case sendAgain
        case skip
    }

    struct Failure: Equatable {
        let id: SyncRecordID?
        let code: CKError.Code
    }

    struct Sent: Equatable {
        let saved: [SyncRecordID]
        let deleted: [SyncRecordID]
        let failedSaves: [Failure]
        let failedDeletes: [Failure]
    }

    struct Settle: Equatable {
        let finished: [SyncChange]
        let staleDeletions: [SyncRecordID]
        let deleted: [SyncRecordID]
        let failed: Set<SyncKey>
        let problem: SyncSendProblem?
        let updatesProblem: Bool
    }
}

extension SyncRoute {
    static let goneCodes: Set<CKError.Code> = [.unknownItem, .zoneNotFound]

    var receivesOwnZoneDeletion: Bool {
        knowsZones
    }

    func isForeign(_ zoneName: String) -> Bool {
        owners[zoneName] != nil
    }

    func sends(to zoneName: String) -> Bool {
        guard !isShared else {
            return isForeign(zoneName)
        }

        return !isForeign(zoneName) && (isSyncEnabled || zoneName != SyncZone.own)
    }

    func receives(from zoneName: String) -> Bool {
        guard !isShared else {
            return SyncZone.walletID(of: zoneName) != nil
        }

        return isSyncEnabled || zoneName != SyncZone.own
    }

    func unsentDeletionZone(of change: SyncChange) -> String? {
        guard
            !isShared,
            change.isDeletion,
            change.zones.isEmpty,
            sends(to: SyncZone.own)
        else {
            return nil
        }

        return SyncZone.own
    }

    func drops(_ change: SyncChange) -> Bool {
        !isShared && !change.zones.contains(where: isForeign)
    }

    func finish(
        sending: [SyncKey: SyncChange],
        saved: [SyncRecordID],
        deleted: [SyncRecordID]
    ) -> Finish {
        var sending = sending
        var finished: [SyncChange] = []
        var staleDeletions: [SyncRecordID] = []

        for id in saved {
            guard
                let change = sending[id.key],
                change.saveZone == id.zoneName
            else {
                continue
            }

            let stale = change.deleteZones
                .filter { sends(to: $0) }
                .map { SyncRecordID(key: change.key, zoneName: $0) }

            sending.removeValue(forKey: id.key)
            finished.append(change)
            staleDeletions.append(contentsOf: stale)
        }

        let zones = Dictionary(grouping: deleted, by: \.key).mapValues { Set($0.map(\.zoneName)) }

        for (key, deletedZones) in zones {
            guard
                let change = sending[key],
                change.saveZone == nil,
                Set(change.deleteZones.filter { sends(to: $0) }).isSubset(of: deletedZones)
            else {
                continue
            }

            sending.removeValue(forKey: key)
            finished.append(change)
        }

        return Finish(finished: finished, staleDeletions: staleDeletions)
    }

    func retry(after code: CKError.Code) -> Retry {
        switch code {
        case .serverRecordChanged: .resolveConflict
        case .zoneNotFound: isShared ? .skip : .saveZoneAgain
        case .unknownItem: .sendAgain
        default: .skip
        }
    }

    func settle(
        _ sent: Sent,
        sending: [SyncKey: SyncChange]
    ) -> Settle {
        let gone = sent.failedDeletes.filter { Self.goneCodes.contains($0.code) }
        let refused = sent.failedDeletes.filter { !Self.goneCodes.contains($0.code) }
        let deleted = sent.deleted + gone.compactMap(\.id)
        let failed = (sent.failedSaves + refused).compactMap(\.id?.key)
        let codes = (sent.failedSaves + sent.failedDeletes).map(\.code)
        let problem = codes.lazy.compactMap(SyncSendProblem.init).first
        let isSent = !sent.saved.isEmpty || !deleted.isEmpty

        let result = finish(
            sending: sending,
            saved: sent.saved,
            deleted: deleted
        )

        return Settle(
            finished: result.finished,
            staleDeletions: result.staleDeletions,
            deleted: deleted,
            failed: Set(failed),
            problem: problem,
            updatesProblem: !isShared && (problem != nil || isSent)
        )
    }
}

extension SyncRoute.Sent {
    init(
        _ sent: CKSyncEngine.Event.SentRecordZoneChanges,
        saved: [SyncRecordID]
    ) {
        self.init(
            saved: saved,
            deleted: sent.deletedRecordIDs.compactMap(SyncRecordID.init),
            failedSaves: sent.failedRecordSaves.map { failure in
                SyncRoute.Failure(
                    id: SyncRecordID(failure.record.recordID),
                    code: failure.error.code
                )
            },
            failedDeletes: sent.failedRecordDeletes.map { recordID, error in
                SyncRoute.Failure(id: SyncRecordID(recordID), code: error.code)
            }
        )
    }
}
