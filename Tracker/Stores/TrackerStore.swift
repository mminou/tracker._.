import CoreData

final class TrackerStore: NSObject {
    private let context: NSManagedObjectContext
    
    convenience override init() {
        let context = CoreDataManager.shared.context
        self.init(context: context)
    }
    
    init(context: NSManagedObjectContext) {
        self.context = context
        super.init()
    }
    
    func edit(id: UUID, newTracker: Tracker) throws {
        let fetchRequest: NSFetchRequest<TrackerCoreData> = TrackerCoreData.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        let tracker = try context.fetch(fetchRequest)
        guard let existingTracker = tracker.first else { return }
        
        existingTracker.name = newTracker.name
        existingTracker.color = UIColorMarshalling.hexString(from: newTracker.color)
        existingTracker.emoji = newTracker.emoji
        existingTracker.schedule = newTracker.schedule as NSArray
        
        try context.save()
    }
    
    func deleteTracker(id: UUID) throws {
        let fetchRequest: NSFetchRequest<TrackerCoreData> = TrackerCoreData.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        let trackers = try context.fetch(fetchRequest)
        guard let existingTracker = trackers.first else { return }
        
        context.delete(existingTracker)
        try context.save()
    }
}
