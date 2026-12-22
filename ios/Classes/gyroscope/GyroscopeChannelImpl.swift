import Flutter
import CoreMotion

internal class GyroscopeChannelImpl {
    // Kept for the lifetime of the channel, as availability is queried before the events are initiated.
    private let motionManager = CMMotionManager()
    private var eventChannel: FlutterEventChannel?
    private var methodChannel: FlutterMethodChannel?
    private var streamHandler: GyroscopeStreamHandler?

    init(messenger: FlutterBinaryMessenger) {
        eventChannel = FlutterEventChannel(name: Constants.gyroEventChannel, binaryMessenger: messenger)
        methodChannel = FlutterMethodChannel(name: Constants.gyroMethodChannel, binaryMessenger: messenger)
        // Captured weakly, as the messenger retains the handler and would keep this instance alive.
        methodChannel?.setMethodCallHandler { [weak self] call, result in
            guard let self = self else {
                result(FlutterMethodNotImplemented)
                return
            }
            self.onMethodCall(call, result: result)
        }
    }
    
    deinit {
        eventStreamDisposal()
        methodChannel?.setMethodCallHandler(nil)
        methodChannel = nil
    }
    
    private func onMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case Constants.initiateEvents:
            eventStreamSetup()
            result(nil)
        case Constants.isGyroAvailable:
            result(hasGyroAvailability())
        case Constants.cancelEvents:
            eventStreamDisposal()
            result(nil)
        default:
            result(FlutterMethodNotImplemented)
        }
    }
    
    private func eventStreamSetup() {
        // Replacing the handler of an active stream would prevent it from being cancelled.
        guard hasGyroAvailability(), streamHandler == nil else { return }

        streamHandler = GyroscopeStreamHandler(motionManager: motionManager)
        eventChannel?.setStreamHandler(streamHandler)
    }
    
    private func eventStreamDisposal() {
        _ = streamHandler?.onCancel(withArguments: nil)
        eventChannel?.setStreamHandler(nil)
        streamHandler = nil
    }
    
    private func hasGyroAvailability() -> Bool {
        return motionManager.isGyroAvailable
    }
}
