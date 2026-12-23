import Flutter
import CoreMotion

public class FlutterCreditCardPlugin: NSObject, FlutterPlugin {
    private var gyroscopeChannel: GyroscopeChannelImpl?

    public static func register(with registrar: FlutterPluginRegistrar) {
        let instance = FlutterCreditCardPlugin()
        instance.gyroscopeChannel = GyroscopeChannelImpl(messenger: registrar.messenger())
        // Retains the instance and lets the engine call detachFromEngine.
        registrar.publish(instance)
    }
    
    public func detachFromEngine(for registrar: FlutterPluginRegistrar) {
        gyroscopeChannel = nil
    }
}
