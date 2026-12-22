import 'dart:io';

/// Whether the app is running on a mobile platform (Android or iOS).
///
/// Uses `dart:io` instead of `defaultTargetPlatform`, which is Android in
/// widget tests and would call the plugin where it isn't available.
///
/// Not final, so tests can cover the mobile code path.
bool isMobilePlatform = Platform.isIOS || Platform.isAndroid;
