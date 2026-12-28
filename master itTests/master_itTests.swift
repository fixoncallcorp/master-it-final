import CoreData
import XCTest
@testable import master_it

final class master_itTests: XCTestCase {
    func testLocalStoreCanAddAndRemoveTimestamp() throws {
        let persistence = PersistenceController(inMemory: true)
        let context = persistence.container.viewContext
        let fetch = NSFetchRequest<Item>(entityName: "Item")
        XCTAssertEqual(try context.count(for: fetch), 0)
        let item = Item(context: context)
        let chosen = Date(timeIntervalSince1970: 12345)
        item.timestamp = chosen
        try context.save()
        XCTAssertEqual(try context.fetch(fetch).first?.timestamp, chosen)
        context.delete(item)
        try context.save()
        XCTAssertEqual(try context.count(for: fetch), 0)
    }
}
