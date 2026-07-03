import Foundation

final class StatisticsViewModel {
    
    let categoryStore = TrackerCategoryStore()
    let recordStore = TrackerRecordStore()
    
    private var allTrackers: [Tracker] = []
    
    var bestStike = 0
    var perfectDays = 0
    var trackersCompleted = 0
    var avgCount = 0
    var shouldHide = false
    
    func setup() {
        allTrackers = categoriesToTrackers()
        
        bestStike = bestPeriod() ?? 0
        perfectDays = getPerfectDays()
        trackersCompleted = getTrackersCompleted()
        avgCount = getAvgValue()
        
        shouldHide = shouldHideStatistics()
    }
    
    private func shouldHideStatistics() -> Bool {
        if bestStike != 0 || perfectDays != 0 || trackersCompleted != 0 || avgCount != 0 {
            return false
        }
        return true
    }
    
    private func categoriesToTrackers() -> [Tracker] {
        let categories = categoryStore.trackerCategories
        let result = categories.flatMap { $0.trackers }
        return result
    }
}

// MARK: - BestPeriod

extension StatisticsViewModel {
    private func bestPeriod() -> Int? {
        var bestOfTheBest = 0
        for tracker in allTrackers {
            let helper = BestPeriodHelper()
            let schedule = tracker.schedule.compactMap(convertToAppleWeekday(_:))
            let completions = getCompletions(id: tracker.id)
            guard let start = completions.first else { return nil }
            guard let finish = completions.last else { return nil }
            let timeLine = helper.validTimeline(start: start, finish: finish, schedule: schedule)
            let bestStrike = helper.getBestStrik(completions: completions, timeline: timeLine)
            
            if bestOfTheBest < bestStrike {
                bestOfTheBest = bestStrike
            }
        }
        return bestOfTheBest
    }
    
    private func getCompletions(id: UUID) -> [Date] {
        let allCompletions = recordStore.getTrackerRecords()
        let completions = allCompletions.filter { record in
            record.id == id
        }
        let onlyDateCompletions = completions.compactMap { record in
            record.date
        }
        return onlyDateCompletions.sorted()
    }
    
    func convertToAppleWeekday(_ weekday: Int) -> Int {
        return weekday == 7 ? 1 : weekday + 1
    }
}

// MARK: - PerfectDays

extension StatisticsViewModel {
    func getPerfectDays() -> Int {
        let helper = PerfectDaysHelper()
        let trackers = categoryStore.trackerCategories.flatMap { $0.trackers }
        let records = recordStore.getTrackerRecords()
        var period = records.compactMap { $0.date }
        period.sort()
        guard let start = period.first else { return 0 }
        guard let finish = period.last else { return 0 }
        return helper.perfectDays(start: start, finish: finish, trackers: trackers, records: records)
    }
}

// MARK: - TrackersCompleted

extension StatisticsViewModel {
    func getTrackersCompleted() -> Int {
        recordStore.getTrackerRecords().count
    }
}

// MARK: - AvgValue

extension StatisticsViewModel {
    func getAvgValue() -> Int {
        let records = recordStore.getTrackerRecords()
        let helper = AvgValueHelper()
        return helper.avgValue(records: records)
    }
}
