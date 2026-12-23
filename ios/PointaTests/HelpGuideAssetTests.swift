import UIKit
import XCTest
@testable import Pointa

final class HelpGuideAssetTests: XCTestCase {
    func testLegacyHelpScreenshotsAreNotShipped() {
        for name in ["HelpHome", "HelpRoom", "HelpTeacher", "HelpPointer"] {
            XCTAssertNil(
                UIImage(named: name),
                "Legacy help screenshot must not ship: \(name)"
            )
        }
    }
}
