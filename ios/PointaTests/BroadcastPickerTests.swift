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

    func testRepeatedPresentsEachTriggerThePickerOnce() throws {
        let controller = BroadcastPickerController(coverColor: .black)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.addSubview(controller.host)
        window.isHidden = false
        defer { window.isHidden = true }
        let button = try XCTUnwrap(BroadcastPickerButtonLocator.firstButton(in: controller.host.picker))
        let target = ButtonTarget()
        button.addTarget(target, action: #selector(ButtonTarget.didTap), for: .touchUpInside)

        for count in 1...4 {
            controller.present()
            XCTAssertEqual(target.tapCount, count - 1)
            RunLoop.main.run(until: Date().addingTimeInterval(0.05))
            XCTAssertEqual(target.tapCount, count)
        }
    }

    func testPickerStaysNaturalSizeAndOpaqueUnderCover() {
        let host = BroadcastPickerHostView(coverColor: .black)
        host.layoutIfNeeded()

        XCTAssertEqual(host.picker.bounds.size, BroadcastPickerHostView.pickerSize)
        XCTAssertEqual(host.picker.alpha, 1)
        XCTAssertEqual(host.alpha, 1)
        XCTAssertFalse(host.picker.isHidden)
        XCTAssertFalse(host.isUserInteractionEnabled)
        XCTAssertTrue(host.subviews.last === host.cover)
        XCTAssertTrue(host.cover.frame.contains(host.picker.frame))
        XCTAssertEqual(host.cover.alpha, 1)
    }
}

private final class ButtonTarget: NSObject {
    private(set) var tapCount = 0

    @objc func didTap() {
        tapCount += 1
    }
}
