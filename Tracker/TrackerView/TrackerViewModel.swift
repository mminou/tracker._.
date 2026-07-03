import Foundation

typealias Binding<T> = (T) -> Void

final class TrackerViewModel {
    private var currentCategories: [TrackerCategory] = [] {
        didSet {
            onCategoryChanged?(())
        }
    }
    private var visibleCategories: [TrackerCategory] = [] {
        didSet {
            onCategoryChanged?(())
            categoryDidUpdate?(())
        }
    }
    var shouldShowCollection: Bool {
        visibleCategories.isEmpty
    }
    var shouldShowFiltersButton: Bool {
        currentCategories.isEmpty && currentFilter == .all
    }
    var onCategoryChanged: Binding<Void>?
    var categoryDidUpdate: Binding<Void>?
    
    private let trackerCategoryStore = TrackerCategoryStore()
    private let trackerRecordStore = TrackerRecordStore()
    private let trackerStore = TrackerStore()
    
    var currentFilter: Filters = .all
    
    func setDelegate() {
        trackerCategoryStore.delegate = self
    }
    
    func numberOfItemsInSection(section: Int) -> Int {
        visibleCategories[section].trackers.count
    }
    
    func currentTracker(indexPathSection: Int, indexPathRow: Int) -> Tracker {
        visibleCategories[indexPathSection].trackers[indexPathRow]
    }
    
    func currentCategory(indexPathSection: Int) -> String {
        visibleCategories[indexPathSection].title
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
        let completedTracker = trackerRecordStore.getTrackerRecords()
        return completedTracker.filter { $0.id == currentTrackerId }
    }
    
    private func isSameDate(firstDate: Date, secondDate: Date) -> Bool {
        let firstComponents = Calendar.current.dateComponents([.year, .month, .day], from: firstDate)
        let secondComponents = Calendar.current.dateComponents([.year, .month, .day], from: secondDate)
        return firstComponents.year == secondComponents.year && firstComponents.month == secondComponents.month && firstComponents.day == secondComponents.day
    }
    
    func numberOfSections() -> Int {
        visibleCategories.count
    }
    
    func headerTitle(indexPathSection: Int) -> String {
        visibleCategories[indexPathSection].title
    }
    
    func cellButtonPressed(id: UUID, isDone: Bool, currentDate: Date) {
        if !isDone {
            let trackerRecord = TrackerRecord(id: id, date: currentDate)
            trackerRecordStore.addTrackerRecord(record: trackerRecord)
        } else {
            do {
                try trackerRecordStore.deleteRecords(id: id, currentDate: currentDate)
            } catch {
                print(error.localizedDescription)
            }
        }
    }
    
    func currentDateTrackers(date: Date) {
        let day = Calendar.current.component(.weekday, from: date)
        let adjustedDay = (day + 5) % 7 + 1
        currentCategories = trackerCategoryStore.trackerCategories.compactMap({ categories in
            let filteredTrackers = categories.trackers.filter { tracker in
                tracker.schedule.contains(adjustedDay)
            }
            return filteredTrackers.isEmpty ? nil : TrackerCategory(title: categories.title, trackers: filteredTrackers)
        })
        visibleCategories = currentCategories
    }
    
    func searchBarTestDidChange(text: String) {
        if text != "" {
            visibleCategories = currentCategories.compactMap { category in
                let filtered = category.trackers.filter {
                    $0.name.localizedCaseInsensitiveContains(text)
                }
                if filtered.isEmpty { return nil }
                return TrackerCategory(title: category.title, trackers: filtered)
            }
        } else {
            visibleCategories = currentCategories
        }
    }
    
    func deleteTracker(id: UUID) {
        do {
            try trackerStore.deleteTracker(id: id)
        } catch {
            print(error.localizedDescription)
        }
    }
    
    func showCompletedTrackers(currentDate: Date) {
        visibleCategories = currentCategories.compactMap { category in
            let filtered = category.trackers.filter {
                isDoneCell(currentTrackerId: $0.id, currentDate: currentDate)
            }
            if filtered.isEmpty { return nil }
            return TrackerCategory(title: category.title, trackers: filtered)
        }
    }
    
    func showUnfinishedTrackers(currentDate: Date) {
        visibleCategories = currentCategories.compactMap { category in
            let filtered = category.trackers.filter {
                !isDoneCell(currentTrackerId: $0.id, currentDate: currentDate)
            }
            if filtered.isEmpty { return nil }
            return TrackerCategory(title: category.title, trackers: filtered)
        }
    }
}

extension TrackerViewModel: TrackerCategoryStoreDelegate {
    func didUpdate() {
        currentDateTrackers(date: Date())
        categoryDidUpdate?(())
    }
}

// MARK: - Analytics

extension TrackerViewModel {
    func doOpenReport() {
        Analytics.doReportEvent(event: "open", screen: "Main", item: "")
    }
    
    func doCloseReport() {
        Analytics.doReportEvent(event: "close", screen: "Main", item: "")
    }
    
    func doAddTrackerButtonTappedReport() {
        Analytics.doReportEvent(event: "click", screen: "Main", item: "add_track")
    }
    
    func doTrackerDoneTappedReport() {
        Analytics.doReportEvent(event: "click", screen: "Main", item: "track")
    }
    
    func doFiltersButtonTappedReport() {
        Analytics.doReportEvent(event: "click", screen: "Main", item: "filter")
    }
    
    func doEditContextMenuButtonTappedReport() {
        Analytics.doReportEvent(event: "click", screen: "Main", item: "edit")
    }
    
    func doDeleteContextMenuButtonTappedReport() {
        Analytics.doReportEvent(event: "click", screen: "Main", item: "delete")
    }
}
