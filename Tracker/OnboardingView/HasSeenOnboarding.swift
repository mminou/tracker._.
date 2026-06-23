import Foundation
final class HasSeenOnboarding {
    let shared = HasSeenOnboarding()
    private init() {}
    
    static private let key: String = "hasSeenOnboarding"
    static var has: Bool {
        get {
            UserDefaults.standard.bool(forKey: self.key)
        }
        set {
            UserDefaults.standard.set(newValue, forKey: key)
        }
    }
}
