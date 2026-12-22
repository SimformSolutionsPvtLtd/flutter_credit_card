import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:flutter_credit_card/src/float_animation_builder.dart';
import 'package:flutter_credit_card/src/floating_animation/floating_event.dart';
import 'package:flutter_credit_card/src/plugin/flutter_credit_card_method_channel.dart';
import 'package:flutter_credit_card/src/plugin/flutter_credit_card_platform_interface.dart';
import 'package:flutter_credit_card/src/plugin/mobile_platform_io.dart';
import 'package:flutter_credit_card/src/utils/constants.dart';
import 'package:flutter_credit_card/src/utils/enumerations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const Key first = Key('first');
const Key second = Key('second');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeGyroscope gyroscope;

  setUp(() {
    final bool wasMobilePlatform = isMobilePlatform;
    isMobilePlatform = true;
    addTearDown(() => isMobilePlatform = wasMobilePlatform);

    FlutterCreditCardPlatform.instance = MethodChannelFlutterCreditCard();
    gyroscope = FakeGyroscope()..attach();
    addTearDown(gyroscope.detach);
  });

  test('maps the native values to their axes', () async {
    final FlutterCreditCardPlatform platform =
        FlutterCreditCardPlatform.instance;
    await platform.initialize();
    final Future<FloatingEvent> nextEvent = platform.floatingStream!.first;
    await pumpEventQueue();

    gyroscope.rotate();

    final FloatingEvent event = await nextEvent;
    expect(event.type, FloatingType.gyroscope);
    expect(<double>[event.x, event.y, event.z], <double>[5, 6, 7]);
  });

  test('initializes again after a failed attempt', () async {
    final FlutterCreditCardPlatform platform =
        FlutterCreditCardPlatform.instance;
    gyroscope.detach();
    await expectLater(
      platform.initialize(),
      throwsA(isA<MissingPluginException>()),
    );

    gyroscope.attach();
    await platform.initialize();

    expect(platform.isGyroscopeAvailable, isTrue);
  });

  group('single card', () {
    testWidgets('tilts with the device', (WidgetTester tester) async {
      await tester.pumpCards(<Widget>[card(first)]);

      await expectTilts(tester, gyroscope, first);
    });

    testWidgets('stops the gyroscope when removed', (
      WidgetTester tester,
    ) async {
      await tester.pumpCards(<Widget>[card(first)]);
      expect(gyroscope.isRunning, isTrue);

      await tester.pumpCards(<Widget>[]);

      expect(gyroscope.isRunning, isFalse);
    });

    testWidgets('does not start the gyroscope when floating is disabled', (
      WidgetTester tester,
    ) async {
      await tester.pumpCards(<Widget>[card(first, isFloating: false)]);

      expect(gyroscope.isRunning, isFalse);
    });

    testWidgets('tilts again after floating is disabled and enabled', (
      WidgetTester tester,
    ) async {
      await tester.pumpCards(<Widget>[card(first)]);
      await tester.pumpCards(<Widget>[card(first, isFloating: false)]);
      expect(gyroscope.isRunning, isFalse);

      await tester.pumpCards(<Widget>[card(first)]);

      await expectTilts(tester, gyroscope, first);
    });

    testWidgets('stops in the background and tilts again when resumed', (
      WidgetTester tester,
    ) async {
      await tester.pumpCards(<Widget>[card(first)]);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pumpAndSettle();
      expect(gyroscope.isRunning, isFalse);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      await expectTilts(tester, gyroscope, first);
    });

    testWidgets('stops the gyroscope when removed after a config change', (
      WidgetTester tester,
    ) async {
      await tester.pumpCards(<Widget>[card(first)]);
      await tester.pumpCards(<Widget>[
        card(first, config: const FloatingConfig(isGlareEnabled: false)),
      ]);
      await expectTilts(tester, gyroscope, first);

      await tester.pumpCards(<Widget>[]);

      expect(gyroscope.isRunning, isFalse);
    });

    testWidgets('stops when added while inactive and the app is hidden', (
      WidgetTester tester,
    ) async {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      addTearDown(
        () => tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        ),
      );
      await tester.pumpCards(<Widget>[card(first)]);
      expect(gyroscope.isRunning, isTrue);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      await tester.pump();

      expect(gyroscope.isRunning, isFalse);
    });

    testWidgets('tilts while showing its back side', (
      WidgetTester tester,
    ) async {
      await tester.pumpCards(<Widget>[card(first, showBackView: true)]);

      await expectTilts(tester, gyroscope, first);
    });

    testWidgets('tilts when added after the last one was removed', (
      WidgetTester tester,
    ) async {
      await tester.pumpCards(<Widget>[card(first)]);
      await tester.pumpCards(<Widget>[]);

      await tester.pumpCards(<Widget>[card(second)]);

      await expectTilts(tester, gyroscope, second);
    });
  });

  group('while initializing, the gyroscope does not start when', () {
    testWidgets('the card is removed', (WidgetTester tester) async {
      final Completer<void> initialization = gyroscope.delayInitialization();
      await tester.pumpCards(<Widget>[card(first)]);
      await tester.pumpCards(<Widget>[]);

      initialization.complete();
      await tester.pumpAndSettle();

      expect(gyroscope.initiateCount, 1);
      expect(gyroscope.isRunning, isFalse);
    });

    testWidgets('floating is disabled', (WidgetTester tester) async {
      final Completer<void> initialization = gyroscope.delayInitialization();
      await tester.pumpCards(<Widget>[card(first)]);
      await tester.pumpCards(<Widget>[card(first, isFloating: false)]);

      initialization.complete();
      await tester.pumpAndSettle();

      expect(gyroscope.initiateCount, 1);
      expect(gyroscope.isRunning, isFalse);
    });

    testWidgets('the app goes to the background', (WidgetTester tester) async {
      final Completer<void> initialization = gyroscope.delayInitialization();
      await tester.pumpCards(<Widget>[card(first)]);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      addTearDown(
        () => tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        ),
      );

      initialization.complete();
      await tester.pumpAndSettle();

      expect(gyroscope.initiateCount, 1);
      expect(gyroscope.isRunning, isFalse);
    });
  });

  group('without a gyroscope', () {
    testWidgets('follows the pointer instead', (WidgetTester tester) async {
      gyroscope.isAvailable = false;

      await tester.pumpCards(<Widget>[card(first)]);

      expect(gyroscope.initiateCount, 0);
      expect(gyroscope.isRunning, isFalse);

      final Matrix4 before = tester.cardTransform(first);
      final TestGesture mouse = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      addTearDown(mouse.removePointer);
      final Rect area = tester.getRect(find.byKey(first));
      await mouse.addPointer(location: area.center);
      // The effect builds up over time after the pointer enters.
      await tester.pump(const Duration(seconds: 1));
      // Real time, as the pointer events are throttled by the system clock.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await mouse.moveTo(area.center + const Offset(40, 20));
      await tester.pumpAndSettle();

      expect(tester.cardTransform(first), isNot(before));
    });
  });

  group('multiple cards', () {
    testWidgets('all tilt with the device', (WidgetTester tester) async {
      await tester.pumpCards(<Widget>[card(first), card(second)]);

      await expectTilts(tester, gyroscope, first);
      await expectTilts(tester, gyroscope, second);
    });

    testWidgets('removing one keeps the other tilting', (
      WidgetTester tester,
    ) async {
      await tester.pumpCards(<Widget>[card(first), card(second)]);

      await tester.pumpCards(<Widget>[card(first)]);

      await expectTilts(tester, gyroscope, first);
    });

    testWidgets('disabling one keeps the other tilting', (
      WidgetTester tester,
    ) async {
      await tester.pumpCards(<Widget>[card(first), card(second)]);

      await tester.pumpCards(<Widget>[
        card(first),
        card(second, isFloating: false),
      ]);

      await expectTilts(tester, gyroscope, first);
    });

    testWidgets('removing a non floating card keeps the other tilting', (
      WidgetTester tester,
    ) async {
      await tester.pumpCards(<Widget>[
        card(first),
        card(second, isFloating: false),
      ]);

      await tester.pumpCards(<Widget>[card(first)]);

      await expectTilts(tester, gyroscope, first);
    });

    testWidgets('changing the config of one keeps both tilting', (
      WidgetTester tester,
    ) async {
      await tester.pumpCards(<Widget>[card(first), card(second)]);

      await tester.pumpCards(<Widget>[
        card(first, config: const FloatingConfig(isGlareEnabled: false)),
        card(second),
      ]);

      await expectTilts(tester, gyroscope, first);
      await expectTilts(tester, gyroscope, second);
    });

    testWidgets('stop in the background and all tilt again when resumed', (
      WidgetTester tester,
    ) async {
      await tester.pumpCards(<Widget>[card(first), card(second)]);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pumpAndSettle();
      expect(gyroscope.isRunning, isFalse);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      await expectTilts(tester, gyroscope, first);
      await expectTilts(tester, gyroscope, second);
    });

    testWidgets('removing all stops the gyroscope', (
      WidgetTester tester,
    ) async {
      await tester.pumpCards(<Widget>[card(first), card(second)]);

      await tester.pumpCards(<Widget>[card(first)]);
      await tester.pumpCards(<Widget>[]);

      expect(gyroscope.isRunning, isFalse);
    });

    testWidgets('initiate the native events only once', (
      WidgetTester tester,
    ) async {
      await tester.pumpCards(<Widget>[card(first)]);
      await tester.pumpCards(<Widget>[card(first), card(second)]);

      expect(gyroscope.initiateCount, 1);
    });
  });
}

Widget card(
  Key key, {
  bool showBackView = false,
  bool isFloating = true,
  FloatingConfig config = const FloatingConfig(),
}) => CreditCardWidget(
  key: key,
  cardNumber: '',
  expiryDate: '',
  cardHolderName: '',
  cvvCode: '',
  showBackView: showBackView,
  enableFloatingCard: isFloating,
  floatingConfig: config,
  onCreditCardWidgetChange: (_) {},
);

Widget app(List<Widget> cards) => MaterialApp(
  home: Scaffold(
    body: SingleChildScrollView(child: Column(children: cards)),
  ),
);

Future<void> expectTilts(
  WidgetTester tester,
  FakeGyroscope gyroscope,
  Key key,
) async {
  final Matrix4 before = tester.cardTransform(key);
  gyroscope.rotate();
  await tester.pumpAndSettle();
  expect(
    tester.cardTransform(key),
    isNot(before),
    reason: 'The card should follow the device.',
  );
}

extension on WidgetTester {
  Future<void> pumpCards(List<Widget> cards) async {
    await pumpWidget(app(cards));
    await pumpAndSettle();
  }

  Matrix4 cardTransform(Key key) => widget<Transform>(
    find
        .descendant(
          of: find.descendant(
            of: find.byKey(key),
            matching: find.byWidgetPredicate(
              (Widget widget) =>
                  widget is FloatAnimationBuilder && widget.isEnabled,
            ),
          ),
          matching: find.byType(Transform),
        )
        .first,
  ).transform;
}

/// Stands in for the native side of the plugin, behind the real channels.
class FakeGyroscope {
  static const MethodChannel _methodChannel = MethodChannel(
    AppConstants.gyroMethodChannelName,
  );
  static const MethodChannel _eventChannel = MethodChannel(
    AppConstants.gyroEventChannelName,
  );

  bool isAvailable = true;

  Future<void>? _initialization;

  bool isRunning = false;
  int initiateCount = 0;

  TestDefaultBinaryMessenger get _messenger =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

  void attach() {
    _messenger
      ..setMockMethodCallHandler(_methodChannel, (MethodCall call) async {
        switch (call.method) {
          case AppConstants.isGyroAvailableMethod:
            await _initialization;
            return isAvailable;
          case AppConstants.initiateMethod:
            initiateCount++;
            return null;
          default:
            // As on the native side, so a call to a removed method is noticed.
            throw MissingPluginException(call.method);
        }
      })
      ..setMockMethodCallHandler(_eventChannel, (MethodCall call) async {
        isRunning = call.method == 'listen';
        return null;
      });
  }

  /// Holds the availability reply until the returned completer completes.
  ///
  /// Call it inside the test body, so it completes in the test's fake time.
  Completer<void> delayInitialization() {
    final Completer<void> completer = Completer<void>();
    _initialization = completer.future;
    return completer;
  }

  void detach() {
    _messenger
      ..setMockMethodCallHandler(_methodChannel, null)
      ..setMockMethodCallHandler(_eventChannel, null);
  }

  void rotate() {
    if (!isRunning) {
      return;
    }
    _messenger.handlePlatformMessage(
      AppConstants.gyroEventChannelName,
      const StandardMethodCodec().encodeSuccessEnvelope(<double>[5, 6, 7]),
      null,
    );
  }
}
