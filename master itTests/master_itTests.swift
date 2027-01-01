import CoreData
import XCTest
@testable import master_it

final class master_itTests: XCTestCase {
    func testLocalStoreCanAddAndRemoveTimestamp() throws {
        let persistence = PersistenceController(inMemory: true)
        XCTAssertNil(persistence.loadError)
        let context = persistence.container.viewContext
        let fetch = NSFetchRequest<Item>(entityName: "Item")
        XCTAssertEqual(try context.count(for: fetch), 0)
        let entity = try XCTUnwrap(NSEntityDescription.entity(forEntityName: "Item", in: context))
        let item = Item(entity: entity, insertInto: context)
        let chosen = Date(timeIntervalSince1970: 12345)
        item.timestamp = chosen
        try context.save()
        XCTAssertEqual(try context.fetch(fetch).first?.timestamp, chosen)
        context.delete(item)
        try context.save()
        XCTAssertEqual(try context.count(for: fetch), 0)
    }

    func testUnavailableStoreReportsErrorWithoutFallback() throws {
        // The simulator can redirect or recover system paths such as /dev/null.
        // A unique, absent SQLite file opened read-only in our own temporary
        // directory cannot be created by Core Data's normal recovery path.
        let dir = FileManager.default.temporaryDirectory
            .appendingPathComponent("missing-store-" + UUID().uuidString, isDirectory: true)
        try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: false)
        defer { try? FileManager.default.removeItem(at: dir) }
        let url = dir.appendingPathComponent("missing.sqlite")
        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path))
        let description = NSPersistentStoreDescription(url: url)
        description.type = NSSQLiteStoreType
        description.cloudKitContainerOptions = nil
        description.isReadOnly = true
        description.shouldMigrateStoreAutomatically = false
        description.shouldInferMappingModelAutomatically = false
        let persistence = PersistenceController(testStoreDescription: description)
        XCTAssertNotNil(persistence.loadError)
        XCTAssertTrue(persistence.container.persistentStoreCoordinator.persistentStores.isEmpty)
        XCTAssertFalse(FileManager.default.fileExists(atPath: url.path))
    }

    func testSaveFailureRollsBackPendingChanges() throws {
        let persistence = PersistenceController(inMemory: true)
        XCTAssertNil(persistence.loadError)
        let context = RejectingSaveContext(concurrencyType: .mainQueueConcurrencyType)
        context.persistentStoreCoordinator = persistence.container.persistentStoreCoordinator
        let entity = try XCTUnwrap(NSEntityDescription.entity(forEntityName: "Item", in: context))
        let item = Item(entity: entity, insertInto: context)
        item.timestamp = Date()
        XCTAssertThrowsError(try PersistenceController.saveOrRollback(context))
        XCTAssertFalse(context.hasChanges)
    }
}

private final class RejectingSaveContext: NSManagedObjectContext {
    override func save() throws {
        throw NSError(domain: "DiagnosticSaveFailure", code: 1)
    }
}
