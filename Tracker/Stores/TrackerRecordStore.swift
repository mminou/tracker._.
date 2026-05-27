import CoreData

final class TrackerRecordStore: NSObject {
    private let context: NSManagedObjectContext
    
    convenience override init() {
        let context = CoreDataManager.shared.context
        self.init(context: context)
    }
    
    init(context: NSManagedObjectContext) {
        self.context = context
        super.init()
    }
    
    func addTrackerRecord(record: TrackerRecord) {
        let entity = TrackerRecordCoreData(context: context)
        entity.id = record.id
        entity.date = record.date
        
        try? context.save()
    }
    
    func getTrackerRecords() -> [TrackerRecord] {
        let request: NSFetchRequest<TrackerRecordCoreData> = TrackerRecordCoreData.fetchRequest()
        let object = (try? context.fetch(request)) ?? []
        return object.map {
            TrackerRecord(id: $0.id ?? UUID(),
                          date: $0.date ?? Date())
        }
    }
    
    func deleteRecords(id: UUID, currentDate: Date) throws {
        let targetDate = Date()
        let calendar = Calendar.current
        let startOfDay = calendar.startOfDay(for: targetDate)
        let endOfDay = calendar.date(byAdding: DateComponents(day: 1, second: -1), to: startOfDay) ?? targetDate
        
        let request: NSFetchRequest<TrackerRecordCoreData> = TrackerRecordCoreData.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@ AND date >= %@ AND date <= %@", id as CVarArg, startOfDay as CVarArg, endOfDay as CVarArg)
        
        let object = try context.fetch(request)
        for object in object {
            context.delete(object)
        }
        try context.save()
    }
}
