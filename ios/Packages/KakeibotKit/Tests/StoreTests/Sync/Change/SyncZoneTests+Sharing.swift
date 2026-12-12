import Core
import Foundation
@testable import Store
import Testing

extension SyncZoneTests {
    @Test
    func endsForeignSharingAndDropsPendingRows() async throws {
        let setup = try await SyncTests.Setup()
        let walletID = try await setup.walletID()
        let id = try #require(Wallet.ID(walletID))

        try await setup.joinForeignShare(of: walletID)
        let changes = try await setup.database.pendingSyncChanges()
        try await setup.database.removeSyncChanges(changes)
        try await setup.execute("UPDATE wallet SET name = 'x' WHERE id = '\(walletID)'")

        try await setup.database.endSharing(id, at: StoreFixture.now)

        #expect(try await setup.pendingKeys() == [])
        #expect(try await setup.value("SELECT COUNT(*) FROM sync_share") == "0")
        #expect(try await setup.value("SELECT COUNT(*) FROM sync_record") == "0")
    }

    @Test
    func resetsOnlyForeignZonesForSharedDatabase() async throws {
        let setup = try await SyncTests.Setup()
        let walletID = try await setup.walletID()
        let own = SyncKey(table: .noSpendDay, id: "2026-10-01").own

        try await setup.joinForeignShare(of: walletID)
        try await setup.database.saveSyncSystemFields([own: Data([2])])
        try await setup.database.saveSyncEngineState(Data([3]), isShared: false)
        try await setup.database.saveSyncEngineState(Data([4]), isShared: true)

        try await setup.database.resetSync(isShared: true)

        #expect(try await setup.value("SELECT COUNT(*) FROM sync_record") == "1")
        #expect(try await setup.database.syncSystemFields(for: own) == Data([2]))
        #expect(try await setup.database.syncEngineState(isShared: false) == Data([3]))
        #expect(try await setup.database.syncEngineState(isShared: true) == nil)
    }

    @Test
    func keepsSharedWalletStateWhenTurningOff() async throws {
        let setup = try await SyncTests.Setup()
        let walletID = try await setup.walletID()
        let id = try #require(Wallet.ID(walletID))
        let shared = SyncKey(table: .wallet, id: walletID)
        let own = SyncKey(table: .noSpendDay, id: "2026-10-01")
        let zoned = shared.recordID(in: SyncZone.wallet(id))
        let insert = "INSERT INTO no_spend_day (date, created_at) VALUES ('2026-10-01', 'x')"
        try await setup.database.startSharing(id)
        try await setup.execute(insert)
        try await setup.database.saveSyncSystemFields([zoned: Data([1]), own.own: Data([2])])

        try await setup.database.turnOffSync()
        let keys = try await Set(setup.pendingKeys())

        #expect(keys.contains(shared))
        #expect(!keys.contains(own))
        #expect(try await setup.database.syncSystemFields(for: zoned) == Data([1]))
        #expect(try await setup.database.syncSystemFields(for: own.own) == nil)
    }

    @Test
    func queuesNothingForSharedZoneWhenReplacingLocal() async throws {
        let setup = try await SyncTests.Setup(enabled: false)
        let walletID = try await setup.walletID()
        let id = try #require(Wallet.ID(walletID))

        try await setup.database.startSharing(id)
        try await setup.database.saveSyncEngineState(Data([1]), isShared: true)

        try await setup.database.turnOnSyncReplacingLocal()

        #expect(try await setup.database.isSyncEnabled())
        #expect(try await setup.database.syncEngineState(isShared: true) == nil)
        #expect(try await setup.pendingKeys() == [])
        #expect(try await setup.value("SELECT COUNT(*) FROM wallet") == "0")
        #expect(try await setup.value("SELECT COUNT(*) FROM sync_record") == "0")
    }

    @Test
    func endsSharingAndQueuesRowsToOwnZone() async throws {
        let setup = try await SyncTests.Setup()
        let walletID = try await setup.walletID()
        let id = try #require(Wallet.ID(walletID))
        let key = SyncKey(table: .wallet, id: walletID)
        let zoned = key.recordID(in: SyncZone.wallet(id))
        try await setup.database.startSharing(id)
        try await setup.database.saveSyncSystemFields([zoned: Data([1])])
        let changes = try await setup.database.pendingSyncChanges()
        try await setup.database.removeSyncChanges(changes)

        try await setup.database.endSharing(id, at: StoreFixture.now)
        let keys = try await Set(setup.pendingKeys())
        let change = try await setup.change(of: key)
        let wallets = try await setup.value("SELECT COUNT(*) FROM wallet WHERE id = '\(walletID)'")

        let categories = try await setup.value("""
        SELECT COUNT(*) FROM category WHERE wallet_id = '\(walletID)'
        """)

        #expect(wallets == "1")
        #expect(try await setup.value("SELECT COUNT(*) FROM sync_share") == "0")
        #expect(try await setup.value("SELECT COUNT(*) FROM sync_record") == "0")
        #expect(keys.contains(key))
        #expect(change.saveZone == SyncZone.own)
        #expect(categories == "0")
        #expect(keys.count > 1)
    }

    @Test
    func endsSharingWithoutQueueingWhenSyncIsOff() async throws {
        let setup = try await SyncTests.Setup(enabled: false)
        let walletID = try await setup.walletID()
        let id = try #require(Wallet.ID(walletID))

        try await setup.database.startSharing(id)
        let changes = try await setup.database.pendingSyncChanges()
        try await setup.database.removeSyncChanges(changes)

        try await setup.database.endSharing(id, at: StoreFixture.now)

        #expect(try await setup.pendingKeys() == [])
        #expect(try await setup.value("SELECT COUNT(*) FROM sync_share") == "0")
    }

    @Test
    func deletesAndRestoresWalletWithSharedCategories() async throws {
        let setup = try await SyncTests.Setup(enabled: false)
        let walletID = try await setup.walletID()
        let id = try #require(Wallet.ID(walletID))
        let categoryID = try await setup.categoryID()

        try await setup.execute("""
        INSERT INTO tag (id, category_id, name, sort_order, archived_at, created_at, updated_at)
        VALUES ('00000000-0000-4000-8000-000000000001', '\(categoryID)', '外食', 0, NULL,
                '2026-01-01T00:00:00Z', '2026-01-01T00:00:00Z')
        """)
        try await setup.database.startSharing(id)

        let counts = try await setup.sharedCounts(of: walletID)
        let deletion = try await setup.database.deleteWallet(id, at: Date(timeIntervalSince1970: 0))
        let deleted = try await setup.sharedCounts(of: walletID)
        try await setup.database.restore(deletion, at: Date())
        let restored = try await setup.sharedCounts(of: walletID)
        let empty = SyncZoneTests.Counts(categories: 0, tags: 0, icons: 0)

        #expect(counts.categories > 0)
        #expect(counts.tags > 0)
        #expect(deleted == empty)
        #expect(restored == counts)
    }

    @Test
    func keepsActiveUntilDeletedSharedWalletIsSent() async throws {
        let setup = try await SyncTests.Setup(enabled: false)
        let walletID = try await setup.walletID()
        let id = try #require(Wallet.ID(walletID))
        let key = SyncKey(table: .wallet, id: walletID)

        try await setup.database.startSharing(id)
        try await setup.database.deleteWallet(id, at: Date(timeIntervalSince1970: 0))
        let change = try await setup.change(of: key)
        let activity = try await setup.database.syncActivityUpdates().first { _ in true }

        #expect(change.isDeletion)
        #expect(try await setup.value("SELECT COUNT(*) FROM sync_share") == "0")
        #expect(activity?.isActive == true)
    }
}
