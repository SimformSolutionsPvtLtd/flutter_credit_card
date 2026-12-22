import 'package:flutter/services.dart';

import '../floating_animation/floating_event.dart';
import '../utils/constants.dart';
import '../utils/enumerations.dart';
import 'flutter_credit_card_platform_interface.dart';
import 'mobile_platform_web.dart'
    if (dart.library.io) 'mobile_platform_io.dart';

/// An implementation of [FlutterCreditCardPlatform] that uses method channels.
class MethodChannelFlutterCreditCard extends FlutterCreditCardPlatform {
  EventChannel? _gyroscopeEventChannel;

  MethodChannel? _methodChannel;

  Stream<FloatingEvent>? _gyroscopeStream;

  bool _isGyroscopeAvailable = false;

  Future<void>? _initialization;

  @override
  bool get isGyroscopeAvailable => _isGyroscopeAvailable;

  @override
  Stream<FloatingEvent>? get floatingStream {
    try {
      _gyroscopeStream ??= _gyroscopeEventChannel
          ?.receiveBroadcastStream()
          .map<FloatingEvent>((dynamic event) {
            final List<double> list = event.cast<double>();
            return FloatingEvent(
              type: FloatingType.gyroscope,
              x: list.first,
              y: list[1],
              z: list[2],
            );
          });
      return _gyroscopeStream as Stream<FloatingEvent>;
    } catch (e) {
      // If a PlatformException is thrown, the plugin is not available on the
      // device.
      _isGyroscopeAvailable = false;
      return null;
    }
  }

  /// Runs once, as the gyroscope is shared by all cards. A failed attempt is
  /// not kept, so the next call tries again.
  @override
  Future<void> initialize() async {
    try {
      await (_initialization ??= _initialize());
    } catch (_) {
      _initialization = null;
      rethrow;
    }
  }

  Future<void> _initialize() async {
    _methodChannel ??= const MethodChannel(AppConstants.gyroMethodChannelName);
    _gyroscopeEventChannel ??= const EventChannel(
      AppConstants.gyroEventChannelName,
    );

    if (isMobilePlatform) {
      _isGyroscopeAvailable =
          await _methodChannel!.invokeMethod<dynamic>(
            AppConstants.isGyroAvailableMethod,
          ) ??
          false;
    } else {
      // Other platforms should not use the gyroscope events.
      _isGyroscopeAvailable = false;
    }
    // We will only initialize event if gyroScope is available.
    if (_isGyroscopeAvailable) {
      await initiateEvents();
    }
  }

  @override
  Future<void> initiateEvents() async =>
      _methodChannel?.invokeMethod<dynamic>(AppConstants.initiateMethod);
}
