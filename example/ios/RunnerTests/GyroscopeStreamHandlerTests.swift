import CoreMotion
import UIKit
import XCTest

@testable import flutter_credit_card

/// Checks that the device's axes are turned to match the axes of the screen.
final class GyroscopeStreamHandlerTests: XCTestCase {
  func testKeepsTheAxesInPortrait() {
    XCTAssertEqual(event(for: .portrait), [1, 2, 3])
  }

  func testTurnsTheAxesInLandscapeRight() {
    XCTAssertEqual(event(for: .landscapeRight), [-2, 1, 3])
  }

  func testTurnsTheAxesInLandscapeLeft() {
    XCTAssertEqual(event(for: .landscapeLeft), [2, -1, 3])
  }

  func testTurnsTheAxesUpsideDown() {
    XCTAssertEqual(event(for: .portraitUpsideDown), [-1, -2, 3])
  }

  /// The event sent to Flutter when the device reports a rotation of (1, 2, 3).
  private func event(for orientation: UIInterfaceOrientation) -> [Double]? {
    let motionManager = FakeMotionManager()
    let handler = GyroscopeStreamHandler(
      motionManager: motionManager,
      getInterfaceOrientation: { orientation }
    )
    var event: [Double]?

    _ = handler.onListen(withArguments: nil) { event = $0 as? [Double] }
    motionManager.handler?(FakeGyroData(), nil)

    return event
  }
}

/// The simulator has no gyroscope.
private final class FakeMotionManager: CMMotionManager {
  var handler: CMGyroHandler?

  override func startGyroUpdates(to queue: OperationQueue, withHandler handler: @escaping CMGyroHandler) {
    self.handler = handler
  }
}

private final class FakeGyroData: CMGyroData {
  override var rotationRate: CMRotationRate { CMRotationRate(x: 1, y: 2, z: 3) }
}
