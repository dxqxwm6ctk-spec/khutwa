import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

const _channel = MethodChannel('khutwa/app_icon');

/// Matches the alternate icon key registered in ios/Runner/Info.plist under
/// CFBundleAlternateIcons.
const _darkIconName = 'DarkIcon';

/// Switches the home-screen icon to the dark variant (assets/icon/
/// app_icon_dark.png) when the system is in dark mode, and back to the
/// default (light) icon otherwise.
///
/// iOS only: `UIApplication.setAlternateIconName` only takes effect while
/// the app is running and only applies going forward (the icon on the home
/// screen updates once the app is backgrounded/closed), so this is best
/// called once at startup — see main.dart. There is no equivalent public API
/// on Android, so this is a no-op there.
Future<void> syncAppIconWithBrightness(BuildContext context) async {
  if (!Platform.isIOS) return;
  final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
  try {
    await _channel.invokeMethod('setAlternateIconName', {
      'iconName': dark ? _darkIconName : null,
    });
  } on PlatformException catch (e) {
    // Best-effort — a failed icon swap must never block app startup.
    debugPrint('app_icon: could not switch icon: ${e.message}');
  }
}
