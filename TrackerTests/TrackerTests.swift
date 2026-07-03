import XCTest
import SnapshotTesting
@testable import Tracker

final class TrackerTests: XCTestCase {

    override func setUpWithError() throws {
    }

    override func tearDownWithError() throws {
    }

    func testMainVCForLightTheme() throws {
        let vc = TrackerViewController()
        let vm = TrackerViewModel()
        vc.initialize(viewModel: vm)
        assertSnapshot(of: vc, as: .image(traits: .init(userInterfaceStyle: .light)), record: false)
    }
    func testMainVCForDarkTheme() throws {
        let vc = TrackerViewController()
        let vm = TrackerViewModel()
        vc.initialize(viewModel: vm)
        assertSnapshot(of: vc, as: .image(traits: .init(userInterfaceStyle: .dark)), record: false)
    }
}
