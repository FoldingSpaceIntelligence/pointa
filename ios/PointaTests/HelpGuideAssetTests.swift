import UIKit
import XCTest
@testable import Pointa

final class HelpGuideAssetTests: XCTestCase {
    func testHelpGuideIncludesAllFourRealScreenshots() {
        for name in ["HelpHome", "HelpRoom", "HelpTeacher", "HelpPointer"] {
            XCTAssertNotNil(UIImage(named: name), "Missing help screenshot: \(name)")
        }
    }
}
