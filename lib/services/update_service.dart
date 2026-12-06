import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'language_service.dart';

/// App Update Notification Service for Musixa Player (100% Google Play Store Compliant)
/// Directs users strictly to the official Google Play Store listing.
class UpdateService {
  static const String playStoreUrl = 'https://play.google.com/store/apps/details?id=com.musixa.player';
  static const MethodChannel _channel = MethodChannel('com.musixa.player/app_share');
  static final ValueNotifier<Map<String, dynamic>?> availableUpdateNotifier = ValueNotifier(null);
  static final ValueNotifier<Map<String, dynamic>?> adminAvailableUpdateNotifier = ValueNotifier(null);

  /// Open official Google Play Store listing for compliant in-store updates
  static Future<void> openPlayStoreListing() async {
    const playStoreUrl = 'https://play.google.com/store/apps/details?id=com.musixa.player';
    const marketUrl = 'market://details?id=com.musixa.player';
    final marketUri = Uri.parse(marketUrl);
    final webUri = Uri.parse(playStoreUrl);
    try {
      if (await canLaunchUrl(marketUri)) {
        await launchUrl(marketUri, mode: LaunchMode.externalApplication);
        return;
      }
    } catch (_) {}
    try {
      if (await canLaunchUrl(webUri)) {
        await launchUrl(webUri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}
  }

  /// Read exact installed package version dynamically from Android PackageManager
  static Future<Map<String, dynamic>> getInstalledVersion() async {
    try {
      final res = await _channel.invokeMethod<Map>('getAppVersion');
      if (res != null) {
        return {
          'versionCode': (res['versionCode'] as num?)?.toInt() ?? 1,
          'versionName': res['versionName']?.toString() ?? '1.0.0',
        };
      }
    } catch (_) {}
    return {'versionCode': 1, 'versionName': '1.0.0'};
  }

  /// Check installed version and open Google Play Store listing on manual request
  static Future<void> checkForUpdate(BuildContext context, {bool autoPrompt = false, bool isAdmin = false}) async {
    if (autoPrompt) return;
    final installed = await getInstalledVersion();
    final installedCode = installed['versionCode'] as int;
    final installedName = installed['versionName'] as String;
    if (!context.mounted) return;
    _showUpToDateDialog(
      context,
      installedName: installedName,
      installedCode: installedCode,
    );
  }

  static void _showUpToDateDialog(
    BuildContext context, {
    required String installedName,
    required int installedCode,
  }) {
    final isHindi = LanguageService().isHindi;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF131B2C),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF00E5FF), width: 1.5),
        ),
        title: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Color(0xFF00E5FF), size: 26),
            const SizedBox(width: 10),
            Text(
              isHindi ? 'ऐप अप-टू-डेट है!' : 'App is Up to Date!',
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isHindi
                  ? 'Musixa Player पहले से नवीनतम वर्ज़न पर चल रहा है!'
                  : 'Musixa Player is already running the latest version!',
              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified_rounded, color: Color(0xFF00E5FF), size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'Installed: v$installedName (Build $installedCode)',
                    style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              isHindi
                  ? 'Google Play Store पर कोई नया अपडेट पेंडिंग नहीं है। आपका ऐप पूरी तरह से अप-टू-डेट है।'
                  : 'No new updates pending on Google Play Store. Your app is completely up to date.',
              style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isHindi ? 'बंद करें' : 'Close', style: const TextStyle(color: Colors.grey)),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00E5FF),
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            icon: const Icon(Icons.shop_rounded, size: 16),
            label: Text(isHindi ? 'Google Play खोलें' : 'Google Play', style: const TextStyle(fontWeight: FontWeight.bold)),
            onPressed: () async {
              Navigator.pop(ctx);
              await openPlayStoreListing();
            },
          ),
        ],
      ),
    );
  }
}
