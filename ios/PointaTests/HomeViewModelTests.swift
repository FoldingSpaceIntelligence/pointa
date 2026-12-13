import AVFoundation
import UIKit
import XCTest
@testable import Pointa

@MainActor
final class HomeViewModelTests: XCTestCase {
    func testPointAnnotationRefreshesPointerLensImmediately() {
        let pointerLens = RecordingPointerLens()
        let model = HomeViewModel(
            environment: ["POINTAT_SERVER_URL": "ws://127.0.0.1:8080"],
            pointerLens: pointerLens
        )

        model.handleAnnotationData(
            Data(#"{"type":"point","x":0.42,"y":0.64}"#.utf8)
        )

        XCTAssertEqual(pointerLens.annotationUpdates.count, 1)
        XCTAssertEqual(pointerLens.annotationUpdates.last?.target?.x, 0.42)
        XCTAssertEqual(pointerLens.annotationUpdates.last?.target?.y, 0.64)
    }
}

@MainActor
private final class RecordingPointerLens: PointerLensControlling {
    var onActiveChanged: ((Bool) -> Void)?
    var onError: ((String) -> Void)?
    var annotationUpdates: [(target: CGPoint?, strokes: [StrokeAnnotation])] = []

    func attach(sourceView: UIView) {}

    func start() -> Bool {
        true
    }

    func stop() {}

    func update(
        image: CGImage,
        target: CGPoint?,
        strokes: [StrokeAnnotation]
    ) {}

    func updateAnnotations(
        target: CGPoint?,
        strokes: [StrokeAnnotation]
    ) {
        annotationUpdates.append((target, strokes))
    }
}
