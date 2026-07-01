import Foundation

final class AvgValueHelper {
    private let currentCalendar: Calendar = {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(secondsFromGMT: 0) ?? TimeZone.current
        return calendar
    }()
    
    func avgValue(records: [TrackerRecord] ) -> Int {
        let grouped = Dictionary(grouping: records) { currentCalendar.startOfDay(for: $0.date) }
        
        let totalCompletions = records.count
        let daysCount = grouped.count
        
        let avg = daysCount == 0 ? 0 : Int(round(Double(totalCompletions) / Double(daysCount)))
        
        return avg
    }
}
