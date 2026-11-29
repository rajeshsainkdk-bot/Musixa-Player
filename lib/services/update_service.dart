import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'language_service.dart';

/// App Update Notification Service for Musixa Player (100% Google Play Store Compliant)
/// Features:
/// - Real-time version check against Cloudflare R2 version manifest
/// - Compliant prompt directing users directly to the official Google Play Store listing
/// - Zero unvetted APK downloads or installation package intents
class UpdateService {
  static const String manifestUrl = 'https://pub-d4f2e58dc2594d0c8dc1f30bbae4344f.r2.dev/update/musixa_player_version.json';
  static const String adminManifestUrl = 'https://pub-d4f2e58dc2594d0c8dc1f30bbae4344f.r2.dev/update/musixa_admin_version.json';
  static const MethodChannel _channel = MethodChannel('com.musixa.player/app_share');
  static const String _prefKeyLastChecked = 'musixa_last_update_check';
  static const String _prefKeyDismissedVersion = 'musixa_dismissed_update_version';
  static const String _prefKeyLastPromptTime = 'musixa_last_update_prompt_time';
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

  /// Check for latest update from Cloudflare R2 manifest
  static Future<void> checkForUpdate(BuildContext context, {bool autoPrompt = false, bool isAdmin = false}) async {
    final isHindi = LanguageService().isHindi;

    // Show immediate progress feedback for manual button click
    if (!autoPrompt && context.mounted) {
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF00E5FF)),
              ),
              const SizedBox(width: 12),
              Text(
                isHindi ? 'अपडेट चेक किया जा रहा है...' : 'Checking for updates on Google Play...',
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ],
          ),
          backgroundColor: const Color(0xFF131B2C),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
        ),
      );
    }

    try {
      final targetManifest = isAdmin ? adminManifestUrl : manifestUrl;
      final ts = DateTime.now().millisecondsSinceEpoch;
      final uri = Uri.parse('$targetManifest?t=$ts');
      final resp = await http.get(
        uri,
        headers: {
          'Cache-Control': 'no-cache, no-store, must-revalidate',
          'Pragma': 'no-cache',
        },
      ).timeout(const Duration(seconds: 6));

      if (resp.statusCode != 200) {
        if (!autoPrompt && context.mounted) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          _showToast(
            context,
            isHindi
                ? 'अपडेट सर्वर से कनेक्ट नहीं हो सका (HTTP ${resp.statusCode})'
                : 'Could not connect to update server (HTTP ${resp.statusCode})',
          );
        }
        return;
      }

      final Map<String, dynamic> data = jsonDecode(utf8.decode(resp.bodyBytes));
      final remoteCode = data['version_code'] as int? ?? 1;
      final remoteName = data['version_name'] as String? ?? '1.0.0';
      final releaseNotes = data['release_notes'] as String? ?? (isHindi ? 'नए फीचर्स और बग फिक्स!' : 'New features & bug fixes!');
      final forceUpdate = data['force_update'] as bool? ?? false;

      final prefs = await SharedPreferences.getInstance();
      final prefKeyDismissed = isAdmin ? '${_prefKeyDismissedVersion}_admin' : _prefKeyDismissedVersion;
      final prefKeyPrompt = isAdmin ? '${_prefKeyLastPromptTime}_admin' : _prefKeyLastPromptTime;

      await prefs.setInt(_prefKeyLastChecked, ts);

      // Get exact installed version from device OS
      final installed = await getInstalledVersion();
      final installedCode = installed['versionCode'] as int;
      final installedName = installed['versionName'] as String;

      debugPrint('Musixa Player Version Check: Installed=$installedCode (v$installedName), Remote=$remoteCode (v$remoteName)');

      // If remote version is newer, prompt user to update on Google Play Store
      if (remoteCode > installedCode) {
        final updateInfo = {
          'remoteCode': remoteCode,
          'remoteName': remoteName,
          'releaseNotes': releaseNotes,
          'forceUpdate': forceUpdate,
        };
        if (isAdmin) {
          adminAvailableUpdateNotifier.value = updateInfo;
        } else {
          availableUpdateNotifier.value = updateInfo;
        }

        if (autoPrompt) {
          final dismissedCode = prefs.getInt(prefKeyDismissed) ?? 0;
          final lastPromptTime = prefs.getInt(prefKeyPrompt) ?? 0;
          if (dismissedCode >= remoteCode && (ts - lastPromptTime) < 12 * 60 * 60 * 1000) {
            return;
          }
        }

        await prefs.setInt(prefKeyPrompt, ts);
        if (context.mounted) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          _showUpdateDialog(
            context,
            remoteName: remoteName,
            releaseNotes: releaseNotes,
            forceUpdate: forceUpdate,
            remoteCode: remoteCode,
          );
        }
      } else {
        if (isAdmin) {
          adminAvailableUpdateNotifier.value = null;
        } else {
          availableUpdateNotifier.value = null;
        }
        if (!autoPrompt && context.mounted) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          _showUpToDateDialog(
            context,
            installedName: installedName,
            installedCode: installedCode,
          );
        }
      }
    } catch (e) {
      if (!autoPrompt && context.mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        _showToast(
          context,
          isHindi ? 'अपडेट चेक करने में त्रुटि: $e' : 'Error checking for updates: $e',
        );
      }
    }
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
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00E5FF),
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: Text(isHindi ? 'ठीक है' : 'OK', style: const TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  static void _showToast(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF101726),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  static void _showUpdateDialog(
    BuildContext context, {
    required String remoteName,
    required String releaseNotes,
    required bool forceUpdate,
    required int remoteCode,
  }) {
    final isHindi = LanguageService().isHindi;
    showDialog(
      context: context,
      barrierDismissible: !forceUpdate,
      builder: (ctx) {
        return PopScope(
          canPop: !forceUpdate,
          child: AlertDialog(
            backgroundColor: const Color(0xFF131B2C),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: const BorderSide(color: Color(0xFF00E5FF), width: 1.5),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00E5FF).withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.system_update_rounded, color: Color(0xFF00E5FF), size: 24),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isHindi ? 'नया अपडेट उपलब्ध है!' : 'New Update Available!',
                        style: GoogleFonts.syne(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                      Text(
                        'v$remoteName (Google Play)',
                        style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isHindi ? 'क्या नया है:' : 'What\'s New:',
                        style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        releaseNotes,
                        style: const TextStyle(color: Colors.white70, fontSize: 12, height: 1.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  isHindi
                      ? 'Google Play Store से नवीनतम वर्ज़न पर सुरक्षित अपडेट करें।'
                      : 'Update securely to the latest version directly from Google Play Store.',
                  style: const TextStyle(color: Colors.grey, fontSize: 11),
                ),
              ],
            ),
            actions: [
              if (!forceUpdate)
                TextButton(
                  onPressed: () async {
                    try {
                      final p = await SharedPreferences.getInstance();
                      await p.setInt(_prefKeyDismissedVersion, remoteCode);
                      await p.setInt(_prefKeyLastPromptTime, DateTime.now().millisecondsSinceEpoch);
                    } catch (_) {}
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
                  child: Text(isHindi ? 'बाद में' : 'Later', style: const TextStyle(color: Colors.grey)),
                ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00E5FF),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                icon: const Icon(Icons.shop_rounded, size: 18),
                label: Text(
                  isHindi ? 'Google Play पर अपडेट करें' : 'Update on Google Play',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
                onPressed: () async {
                  try {
                    final p = await SharedPreferences.getInstance();
                    await p.setInt(_prefKeyDismissedVersion, remoteCode);
                    await p.setInt(_prefKeyLastPromptTime, DateTime.now().millisecondsSinceEpoch);
                  } catch (_) {}
                  if (ctx.mounted) Navigator.pop(ctx);
                  await openPlayStoreListing();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
