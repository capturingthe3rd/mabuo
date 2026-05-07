import XCTest
@testable import RebuildMode

final class RebuildModeTests: XCTestCase {
    func testAppRootViewCanBeReferenced() {
        _ = AppRootView()
    }
}
