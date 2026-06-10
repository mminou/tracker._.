import Foundation

typealias Binding<T> = (T) -> Void

final class TrackerViewModel {
    var currentCategories: [TrackerCategory] = [] {
        didSet {
            onCategoryChanged?(())
        }
    }
    var shouldShowCollection: Bool {
        currentCategories.isEmpty
    }
    var onCategoryChanged: Binding<Void>?
    
    func numberOfItemsInSection(section: Int) -> Int {
        currentCategories[section].trackers.count
    }
    
    func currentTracker(indexPathSection: Int, indexPathRow: Int) -> Tracker {
        currentCategories[indexPathSection].trackers[indexPathRow]
    }
    
    func isDoneCell(currentTrackerId: UUID, currentDate: Date) -> Bool {
        var isDone = false
        let currentCompletedTrackers = currentCompletedTrackers(currentTrackerId: currentTrackerId)
        if !currentCompletedTrackers.isEmpty {
            let currentCompletedTracker = currentCompletedTrackers.filter { isSameDate(firstDate: currentDate, secondDate: $0.date)}
            if !currentCompletedTracker.isEmpty {
                isDone = true
            }
        }
        return isDone
    }
    
    func currentCompletedTrackers(currentTrackerId: UUID) -> [TrackerRecord]  {
        let completedTracker = TrackerRecordStore().getTrackerRecords()
        return completedTracker.filter { $0.id == currentTrackerId }
    }
    
    private func isSameDate(firstDate: Date, secondDate: Date) -> Bool {
        let firstComponents = Calendar.current.dateComponents([.year, .month, .day], from: firstDate)
        let secondComponents = Calendar.current.dateComponents([.year, .month, .day], from: secondDate)
        return firstComponents.year == secondComponents.year && firstComponents.month == secondComponents.month && firstComponents.day == secondComponents.day
    }
    
    func correctDayForm(daysCount: Int) -> String {
        let remainder10 = daysCount % 10
        let remainder100 = daysCount % 100
        if remainder100 >= 11 && remainder100 <= 14 {
            return "\(daysCount) дней"
        }
        switch remainder10 {
        case 1:
            return "\(daysCount) день"
        case 2,3,4:
            return "\(daysCount) дня"
        default:
            return "\(daysCount) дней"
        }
    }
    
    func numberOfSections() -> Int {
        currentCategories.count
    }
    
    func headerTitle(indexPathSection: Int) -> String {
        currentCategories[indexPathSection].title
    }
    
    func cellButtonPressed(id: UUID, isDone: Bool, currentDate: Date) {
        let store = TrackerRecordStore()
        if !isDone {
            let trackerRecord = TrackerRecord(id: id, date: currentDate)
            store.addTrackerRecord(record: trackerRecord)
        } else {
            do {
                try store.deleteRecords(id: id, currentDate: currentDate)
            } catch {
                print(error.localizedDescription)
            }
        }
    }
    
    func currentDateTrackers(date: Date) {
        let day = Calendar.current.component(.weekday, from: date)
        let adjustedDay = (day + 5) % 7 + 1
        let store = TrackerCategoryStore()
        currentCategories = store.trackerCategories.compactMap({ categories in
            let filteredTrackers = categories.trackers.filter { tracker in
                tracker.schedule.contains(adjustedDay)
            }
            return filteredTrackers.isEmpty ? nil : TrackerCategory(title: categories.title, trackers: filteredTrackers)
        })
    }
}
