import CoreData

struct PersistenceController {
    static let shared = PersistenceController()

    static var preview: PersistenceController = {
        let result = PersistenceController(inMemory: true)
        guard result.loadError == nil else { return result }
        let context = result.container.viewContext
        for _ in 0..<10 {
            let item = Item(context: context)
            item.timestamp = Date()
        }
        try? PersistenceController.saveOrRollback(context)
        return result
    }()

    let container: NSPersistentCloudKitContainer
    let loadError: Error?

    // Never substitute an empty store for inaccessible production data.
    init(inMemory: Bool = false, testStoreDescription: NSPersistentStoreDescription? = nil) {
        container = NSPersistentCloudKitContainer(name: "master_it")
        if let testStoreDescription {
            container.persistentStoreDescriptions = [testStoreDescription]
        } else if inMemory {
            let description = NSPersistentStoreDescription()
            description.type = NSInMemoryStoreType
            description.cloudKitContainerOptions = nil
            container.persistentStoreDescriptions = [description]
        }
        container.persistentStoreDescriptions.forEach { $0.shouldAddStoreAsynchronously = false }
        var failure: Error?
        container.loadPersistentStores { _, error in
            if let error { failure = error }
        }
        loadError = failure
        container.viewContext.automaticallyMergesChangesFromParent = true
    }

    static func saveOrRollback(_ context: NSManagedObjectContext) throws {
        do {
            try context.save()
        } catch {
            context.rollback()
            throw error
        }
    }
}
