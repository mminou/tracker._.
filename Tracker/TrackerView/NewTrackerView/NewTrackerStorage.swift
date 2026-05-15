import UIKit

final class NewTrackerStorage {
    static let shared = NewTrackerStorage()
    static var newTracker: NewTracker = NewTracker(name: "", schedule: [])
    static var currentCategory = ""
    
    private init() {}
}

struct NewTracker {
    var name: String
    var schedule: [Int]
}
