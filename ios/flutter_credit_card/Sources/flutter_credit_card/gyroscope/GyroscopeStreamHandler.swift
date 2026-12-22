import CoreMotion
import Flutter
import UIKit

internal class GyroscopeStreamHandler: NSObject, FlutterStreamHandler {
  private let motionManager: CMMotionManager
  private let getInterfaceOrientation: () -> UIInterfaceOrientation

  init(motionManager: CMMotionManager, getInterfaceOrientation: @escaping () -> UIInterfaceOrientation) {
    self.motionManager = motionManager
    self.getInterfaceOrientation = getInterfaceOrientation
    // Gyroscope event interval set to 60 fps, specified in seconds.
    self.motionManager.gyroUpdateInterval = 0.016666
    super.init()
  }

  public func onListen(withArguments arguments: Any?, eventSink sink: @escaping FlutterEventSink) -> FlutterError? {
    // Flutter requires platform channel messages to be sent on the main thread.
    motionManager.startGyroUpdates(to: .main) { [weak self] (gyroData, error) in
      if let self = self, let rotationRate = gyroData?.rotationRate {
        sink(self.processForOrientation(rotationRate))
      }
    }
    return nil
  }

  public func onCancel(withArguments arguments: Any?) -> FlutterError? {
    motionManager.stopGyroUpdates()
    return nil
  }

  /// Turns the device's axes to match the screen's, which can differ from how the device is held.
  private func processForOrientation(_ rotation: CMRotationRate) -> [Double] {
    switch getInterfaceOrientation() {
    case .landscapeRight:
      return [-rotation.y, rotation.x, rotation.z]
    case .landscapeLeft:
      return [rotation.y, -rotation.x, rotation.z]
    case .portraitUpsideDown:
      return [-rotation.x, -rotation.y, rotation.z]
    default:
      return [rotation.x, rotation.y, rotation.z]
    }
  }
}
