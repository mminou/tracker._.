import CoreData

protocol TrackerCategoryStoreDelegate: AnyObject {
    func didUpdate()
}

final class TrackerCategoryStore: NSObject {
    
    private let context: NSManagedObjectContext
    
    weak var delegate: TrackerCategoryStoreDelegate?
    
    private lazy var fetchedResultsController: NSFetchedResultsController<TrackerCategoryCoreData> = {
        let request: NSFetchRequest<TrackerCategoryCoreData> = TrackerCategoryCoreData.fetchRequest()
        request.sortDescriptors = [
            NSSortDescriptor(key: "title", ascending: true)
        ]
        let controller = NSFetchedResultsController(fetchRequest: request,
                                                    managedObjectContext: context,
                                                    sectionNameKeyPath: nil,
                                                    cacheName: nil)
        controller.delegate = self
        return controller
    }()
    
    convenience override init() {
        let context = CoreDataManager.shared.context
        self.init(context: context)
    }
    
    init(context: NSManagedObjectContext) {
        self.context = context
        super.init()
        
        try? fetchedResultsController.performFetch()
    }
    
    var trackerCategories: [TrackerCategory] {
        guard
            let objects = self.fetchedResultsController.fetchedObjects,
            let trackerCategories = try? objects.map({ try makeTrackerCategory(trackerCategoryCoreData: $0) })
        else { return [] }
        return trackerCategories
    }
    
    private func makeTrackerCategory(trackerCategoryCoreData: TrackerCategoryCoreData) throws -> TrackerCategory {
        guard let category = trackerCategoryCoreData.title else {
            throw TrackerCategoryStoreError.decodingErrorInvalidCategory
        }
        
        let coreDataTrackers = trackerCategoryCoreData.trackers as? Set<TrackerCoreData> ?? []
        let trackers: [Tracker] = coreDataTrackers.map { $0.mapping() }
        
        return TrackerCategory(title: category,
                               trackers: trackers)
    }
    
    func addNewTrackerAndCategory(tracker: Tracker, category: String) throws {
        let trackerCoreData = TrackerCoreData(context: context)
        trackerCoreData.id = tracker.id
        trackerCoreData.name = tracker.name
        trackerCoreData.color = UIColorMarshalling.hexString(from: tracker.color)
        trackerCoreData.emoji = tracker.emoji
        trackerCoreData.schedule = tracker.schedule as NSArray
        let trackerCategoryCoreData = TrackerCategoryCoreData(context: context)
        trackerCategoryCoreData.title = category
        
        trackerCategoryCoreData.addToTrackers(trackerCoreData)
        
        try context.save()
    }
    
    func addNewTrackerToCategory(tracker: Tracker, category: String) throws {
        let fetchRequest: NSFetchRequest<TrackerCategoryCoreData> = TrackerCategoryCoreData.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "title == %@", category)
        let categories = try context.fetch(fetchRequest)
        guard let existingCategory = categories.first else { return }
        
        let trackerCoreData = TrackerCoreData(context: context)
        trackerCoreData.id = tracker.id
        trackerCoreData.name = tracker.name
        trackerCoreData.color = UIColorMarshalling.hexString(from: tracker.color)
        trackerCoreData.emoji = tracker.emoji
        trackerCoreData.schedule = tracker.schedule as NSArray
        
        trackerCoreData.trackerCategory = existingCategory
        
        try context.save()
    }
    
    func renameCategory(category: String, newTitle: String) throws {
        let fetchRequest: NSFetchRequest<TrackerCategoryCoreData> = TrackerCategoryCoreData.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "title == %@", category)
        let categories = try context.fetch(fetchRequest)
        guard let existingCategory = categories.first else { return }
        
        existingCategory.title = newTitle
        
        try context.save()
    }
    
    func deleteCategory(category: String) throws {
        let fetchRequest: NSFetchRequest<TrackerCategoryCoreData> = TrackerCategoryCoreData.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "title == %@", category)
        let categories = try context.fetch(fetchRequest)
        guard let existingCategory = categories.first else { return }
        
        context.delete(existingCategory)
        try context.save()
    }
    
    func createNewCategory(name: String) throws {
        let trackerCategoryCoreData = TrackerCategoryCoreData(context: context)
        trackerCategoryCoreData.title = name
        
        try context.save()
    }
}

extension TrackerCategoryStore: NSFetchedResultsControllerDelegate {
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<any NSFetchRequestResult>) {
        delegate?.didUpdate()
    }
}

enum TrackerCategoryStoreError: Error {
    case decodingErrorInvalidCategory
    case decodingErrorInvalidTrackers
}

//MARK: - transformer

@objc(IntArrayTransformer)
final class IntArrayTransformer: ValueTransformer {
    
    override class func transformedValueClass() -> AnyClass {
        NSData.self
    }
    
    override class func allowsReverseTransformation() -> Bool {
        true
    }
    
    override func transformedValue(_ value: Any?) -> Any? {
        guard let intArray = value as? [Int] else { return nil }
        return try? NSKeyedArchiver.archivedData(withRootObject: intArray, requiringSecureCoding: false)
    }
    
    override func reverseTransformedValue(_ value: Any?) -> Any? {
        guard let data = value as? Data else { return nil }
        return try? NSKeyedUnarchiver.unarchivedObject(ofClasses: [NSArray.self, NSNumber.self], from: data) as? [Int]
    }
}
