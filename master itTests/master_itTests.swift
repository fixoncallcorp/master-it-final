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

    func testUnavailableStoreReportsErrorWithoutFallback() {
        let description = NSPersistentStoreDescription(url: URL(fileURLWithPath: "/dev/null/invalid.sqlite"))
        description.type = NSSQLiteStoreType
        description.cloudKitContainerOptions = nil
        let persistence = PersistenceController(testStoreDescription: description)
        XCTAssertNotNil(persistence.loadError)
        XCTAssertTrue(persistence.container.persistentStoreCoordinator.persistentStores.isEmpty)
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
