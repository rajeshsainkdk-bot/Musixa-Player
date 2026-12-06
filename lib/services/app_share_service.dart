import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

class AppShareService {
  static const MethodChannel _channel = MethodChannel('com.musixa.player/app_share');
  static const String playStoreUrl = 'https://play.google.com/store/apps/details?id=com.musixa.player';

  /// Shares official Musixa Player Google Play Store listing link via Android sharesheet.
  static Future<void> shareAppApk() async {
    try {
      final bool? shared = await _channel.invokeMethod<bool>('shareApk');
      if (shared == true) return;
    } catch (_) {}

    try {
      await Share.share(
        'Listen to high-res offline music & watch HD videos with Musixa Player: $playStoreUrl',
        subject: 'Musixa Player on Google Play',
      );
    } catch (_) {}
  }
}
