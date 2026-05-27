import UIKit

extension TrackerCoreData {
    func mapping() -> Tracker {
        Tracker(id: id ?? UUID(),
                name: name ?? "",
                color: UIColorMarshalling().color(from: color ?? "000000"),
                emoji: emoji ?? "",
                schedule: schedule as? [Int] ?? [])
    }
}
