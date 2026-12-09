import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:url_launcher/url_launcher.dart';
import 'language_service.dart';

/// App update service for Musixa Player.
///
/// Uses Google Play's official In-App Updates API (Play Core) to find out
/// whether a newer version is live on Google Play, and lets Google Play
/// download and install it. Nothing is downloaded from anywhere else.
class UpdateService {
  static const String playStoreUrl = 'https://play.google.com/store/apps/details?id=com.musixa.player';
  static const MethodChannel _channel = MethodChannel('com.musixa.player/app_share');
  static final ValueNotifier<Map<String, dynamic>?> availableUpdateNotifier = ValueNotifier(null);
  static final ValueNotifier<Map<String, dynamic>?> adminAvailableUpdateNotifier = ValueNotifier(null);

  /// The automatic prompt is shown at most once per app session.
  static bool _autoPromptShown = false;
  static bool _checking = false;

  /// Open official Google Play Store listing for compliant in-store updates
  static Future<void> openPlayStoreListing() async {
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

  /// Version name shown in the home banner. CI builds use
  /// versionName 1.0.N with versionCode 2000 + N.
  static String _nameForCode(int? code) {
    if (code != null && code > 2000) return '1.0.${code - 2000}';
    return code?.toString() ?? '';
  }

  /// Ask Google Play whether a newer version is available.
  ///
  /// [autoPrompt] true  = silent check on app start/resume: shows the update
  ///                      dialog only when an update really exists, once per session.
  /// [autoPrompt] false = user tapped "Check for update": always shows a result.
  static Future<void> checkForUpdate(BuildContext context, {bool autoPrompt = false, bool isAdmin = false}) async {
    if (_checking) return;
    if (autoPrompt && _autoPromptShown) return;
    _checking = true;

    AppUpdateInfo? info;
    try {
      info = await InAppUpdate.checkForUpdate();
    } catch (_) {
      info = null; // Not installed from Google Play, offline, or Play unavailable.
    } finally {
      _checking = false;
    }

    if (!context.mounted) return;

    final hasUpdate = info != null &&
        (info.updateAvailability == UpdateAvailability.updateAvailable ||
            info.updateAvailability == UpdateAvailability.developerTriggeredUpdateInProgress);

    if (hasUpdate) {
      availableUpdateNotifier.value = {
        'remoteCode': info!.availableVersionCode,
        'remoteName': _nameForCode(info.availableVersionCode),
      };
      if (autoPrompt) _autoPromptShown = true;
      _showUpdateDialog(context, info!);
      return;
    }

    availableUpdateNotifier.value = null;
    if (autoPrompt) return;

    final installed = await getInstalledVersion();
    if (!context.mounted) return;
    if (info == null) {
      _showCouldNotCheckDialog(context);
    } else {
      _showUpToDateDialog(
        context,
        installedName: installed['versionName'] as String,
        installedCode: installed['versionCode'] as int,
      );
    }
  }

  /// Let Google Play run the update. Immediate update shows Google Play's own
  /// full-screen update flow; if that is not allowed, open the Play Store page.
  static Future<void> _startUpdate(AppUpdateInfo info) async {
    try {
      if (info.immediateUpdateAllowed) {
        await InAppUpdate.performImmediateUpdate();
        return;
      }
      if (info.flexibleUpdateAllowed) {
        final result = await InAppUpdate.startFlexibleUpdate();
        if (result == AppUpdateResult.success) {
          await InAppUpdate.completeFlexibleUpdate();
        }
        return;
      }
    } catch (_) {}
    await openPlayStoreListing();
  }

  static Widget _versionChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified_rounded, color: Color(0xFF00E5FF), size: 16),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  static ShapeBorder get _dialogShape => RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF00E5FF), width: 1.5),
      );

  static void _showUpdateDialog(BuildContext context, AppUpdateInfo info) {
    final isHindi = LanguageService().isHindi;
    final newName = _nameForCode(info.availableVersionCode);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF131B2C),
        shape: _dialogShape,
        title: Row(
          children: [
            const Icon(Icons.system_update_rounded, color: Color(0xFF00E5FF), size: 26),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                isHindi ? 'नया अपडेट उपलब्ध है' : 'Update available',
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isHindi
                  ? 'Google Play पर Musixa Player का नया वर्ज़न आ गया है। नए सुधार पाने के लिए अभी अपडेट करें।'
                  : 'A new version of Musixa Player is available on Google Play. Update now to get the latest improvements.',
              style: const TextStyle(color: Colors.white, fontSize: 13.5, height: 1.4),
            ),
            if (newName.isNotEmpty) ...[
              const SizedBox(height: 12),
              _versionChip(isHindi ? 'नया वर्ज़न: v$newName' : 'New version: v$newName'),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isHindi ? 'बाद में' : 'Later', style: const TextStyle(color: Colors.grey)),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00E5FF),
              foregroundColor: Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            icon: const Icon(Icons.download_rounded, size: 16),
            label: Text(isHindi ? 'अपडेट करें' : 'Update', style: const TextStyle(fontWeight: FontWeight.bold)),
            onPressed: () async {
              Navigator.pop(ctx);
              await _startUpdate(info);
            },
          ),
        ],
      ),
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
        shape: _dialogShape,
        title: Row(
          children: [
            const Icon(Icons.check_circle_rounded, color: Color(0xFF00E5FF), size: 26),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                isHindi ? 'ऐप अप-टू-डेट है' : 'App is up to date',
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isHindi
                  ? 'Google Play के अनुसार आपके पास Musixa Player का नवीनतम वर्ज़न है।'
                  : 'Google Play reports that you have the latest version of Musixa Player.',
              style: const TextStyle(color: Colors.white, fontSize: 13.5, height: 1.4),
            ),
            const SizedBox(height: 12),
            _versionChip('Installed: v$installedName (Build $installedCode)'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isHindi ? 'ठीक है' : 'OK', style: const TextStyle(color: Color(0xFF00E5FF))),
          ),
        ],
      ),
    );
  }

  static void _showCouldNotCheckDialog(BuildContext context) {
    final isHindi = LanguageService().isHindi;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF131B2C),
        shape: _dialogShape,
        title: Row(
          children: [
            const Icon(Icons.info_outline_rounded, color: Color(0xFF00E5FF), size: 26),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                isHindi ? 'अपडेट जाँच नहीं हो सकी' : 'Could not check for updates',
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
        content: Text(
          isHindi
              ? 'अभी Google Play से जानकारी नहीं मिल पाई। इंटरनेट कनेक्शन देखें, या Google Play में Musixa Player का पेज खोलकर अपडेट देखें।'
              : 'Google Play could not be reached right now. Check your internet connection, or open Musixa Player on Google Play to look for updates.',
          style: const TextStyle(color: Colors.white, fontSize: 13.5, height: 1.4),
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
            label: Text(isHindi ? 'Google Play खोलें' : 'Open Google Play', style: const TextStyle(fontWeight: FontWeight.bold)),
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
