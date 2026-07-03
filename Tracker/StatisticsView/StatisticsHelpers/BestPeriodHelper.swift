import Foundation

final class BestPeriodHelper {
    var schedule: [Int] = []
    
    private let currentCalendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? TimeZone.current
        return calendar
    }()
    
    func validTimeline(start: Date, finish: Date, schedule: [Int]) -> [Date] {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? TimeZone.current
        var result: [Date] = []
        var current = start
        
        while current <= finish {
            let weekday = currentCalendar.component(.weekday, from: current)
            if schedule.contains(weekday) {
                result.append(current)
            }
            current = currentCalendar.date(byAdding: .day, value: 1, to: current)!
        }
        return result
    }
    
    func getBestStrik(completions: [Date], timeline: [Date]) -> Int {
        var currentStreak = 0
        var maxStreak = 0
        let normalizedCompletions = completions.compactMap(currentCalendar.startOfDay(for:))
        for date in timeline {
            let normalized = currentCalendar.startOfDay(for: date)
            if normalizedCompletions.contains(normalized) {
                currentStreak += 1
                maxStreak = max(maxStreak, currentStreak)
            } else {
                currentStreak = 0
            }
        }
        return maxStreak
    }
}
