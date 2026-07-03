import Foundation

final class PerfectDaysHelper {
    
    private let currentCalendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? TimeZone.current
        return calendar
    }()
    
    func perfectDays(start: Date, finish: Date, trackers: [Tracker], records: [TrackerRecord]) -> Int{
        var perfectDays = 0
        var currentDate = currentCalendar.startOfDay(for: start)
        let finishDate = currentCalendar.startOfDay(for: finish)
        
        while currentDate <= finishDate {
            let day = weekday(for: start)
            
            let currentTrackers = trackers.filter { $0.schedule.contains(day) }
            
            if currentTrackers.isEmpty {
                currentDate = currentCalendar.date(byAdding: .day, value: 1, to: currentDate) ?? Date()
                continue
            }
            
            let completedIds = records.filter { currentCalendar.isDate($0.date, inSameDayAs: currentDate) }.map { $0.id }
            let isPerfect = currentTrackers.allSatisfy {
                completedIds.contains($0.id)
            }
            if isPerfect {
                perfectDays += 1
            }
            
            currentDate = currentCalendar.date(byAdding: .day, value: 1, to: currentDate) ?? Date()
        }
        return perfectDays
    }
    
    private func weekday(for date: Date) -> Int {
        let appleWeekday = currentCalendar.component(.weekday, from: date)
        return appleWeekday == 1 ? 7 : appleWeekday - 1
    }
}
