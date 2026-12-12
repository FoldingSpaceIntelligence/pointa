import UIKit
import XCTest
@testable import Pointa

@MainActor
final class BroadcastPickerTests: XCTestCase {
    func testTriggerForwardsWholeCardTapToNestedPickerButton() {
        let root = UIView()
        let container = UIView()
        let button = UIButton(type: .custom)
        let target = ButtonTarget()
        root.addSubview(container)
        container.addSubview(button)
        button.addTarget(target, action: #selector(ButtonTarget.didTap), for: .touchUpInside)

        XCTAssertTrue(BroadcastPickerButtonLocator.trigger(in: root))
        XCTAssertEqual(target.tapCount, 1)
    }
}

private final class ButtonTarget: NSObject {
    private(set) var tapCount = 0

    @objc func didTap() {
        tapCount += 1
    }
}
