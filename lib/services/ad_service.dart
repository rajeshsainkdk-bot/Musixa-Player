import 'package:flutter/material.dart';

/// Ad-free Pro feature manager for Musixa Player (Google Play Store v1.0).
/// Keeps Pro EQ and Studio audio enhancements unlocked out of the box with zero third-party ad SDKs.
class AdService extends ChangeNotifier {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  bool get isAdFree => true;
  bool get isBannerAdLoaded => false;
  bool get isProFeatureUnlocked => true;
  bool get isRewardedAdLoaded => false;

  Future<void> initialize() async {}

  Future<bool> showRewardedAd({required VoidCallback onRewardEarned}) async {
    onRewardEarned();
    return true;
  }

  void showRewardedAdForProUnlock({required VoidCallback onUnlocked}) {
    onUnlocked();
    notifyListeners();
  }
}

/// Placeholder widget retained for layout compatibility while Musixa Player runs 100% ad-free.
class MusixaBannerAdWidget extends StatelessWidget {
  const MusixaBannerAdWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
