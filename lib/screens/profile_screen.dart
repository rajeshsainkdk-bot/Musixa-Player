import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/player_provider.dart';
import '../services/cloud_backend_service.dart';
import '../services/language_service.dart';
import '../services/update_service.dart';
import '../services/app_share_service.dart';
import '../theme/app_colors.dart';
import '../widgets/mini_player.dart';
import 'auth/auth_screen.dart';
import 'equalizer_screen.dart';

/// ==========================================
/// SCREEN 3: MY PROFILE SCREEN
/// Matching UI Reference (Mockup Screen 3)
/// ==========================================
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LanguageService(),
      builder: (context, _) {
        final backend = Provider.of<CloudBackendService>(context);
        final lang = LanguageService();
        final user = backend.currentUser;

        return Scaffold(
          backgroundColor: const Color(0xFF070B14),
          bottomNavigationBar: const MiniPlayer(),
          appBar: AppBar(
            backgroundColor: const Color(0xFF070B14),
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'My Profile',
              style: GoogleFonts.syne(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_outlined, color: Colors.white),
                onPressed: () => _showSettingsSheet(context, lang),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Column(
              children: [
                // 1. Profile Header Card (Avatar with Glowing Neon Ring + Edit Pencil)
                Center(
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          // Outer Neon Glow Ring
                          Container(
                            width: 96,
                            height: 96,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const SweepGradient(
                                colors: [
                                  Color(0xFF00E5FF),
                                  Color(0xFF7C4DFF),
                                  Color(0xFFFF007A),
                                  Color(0xFF00E5FF),
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF7C4DFF).withOpacity(0.5),
                                  blurRadius: 16,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                          ),
                          // Inner Dark Container
                          Container(
                            width: 86,
                            height: 86,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(0xFF070B14),
                            ),
                            child: Center(
                              child: Text(
                                (user?.fullName.isNotEmpty == true)
                                    ? user!.fullName.substring(0, 1).toUpperCase()
                                    : 'M',
                                style: GoogleFonts.syne(
                                  fontSize: 34,
                                  fontWeight: FontWeight.bold,
                                  foreground: Paint()
                                    ..shader = const LinearGradient(
                                      colors: [Color(0xFF00E5FF), Color(0xFF7C4DFF)],
                                    ).createShader(const Rect.fromLTWH(0, 0, 40, 40)),
                                ),
                              ),
                            ),
                          ),
                          // Pencil Edit Badge at bottom right
                          Positioned(
                            bottom: 2,
                            right: 2,
                            child: Container(
                              width: 26,
                              height: 26,
                              decoration: BoxDecoration(
                                color: const Color(0xFF00E5FF),
                                shape: BoxShape.circle,
                                border: Border.all(color: const Color(0xFF070B14), width: 2),
                              ),
                              child: const Icon(Icons.edit_rounded, color: Colors.black, size: 14),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // User Name
                      Text(
                        (user?.fullName.isNotEmpty == true) ? user!.fullName : 'Musixa User',
                        style: GoogleFonts.syne(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 3),
                      // Subtitle
                      Text(
                        'Pro Audio & Video Player',
                        style: GoogleFonts.outfit(
                          fontSize: 13,
                          color: Colors.white60,
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Purple Free Account Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7C4DFF).withOpacity(0.25),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFF7C4DFF).withOpacity(0.6), width: 1),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(Icons.workspace_premium_rounded, color: Color(0xFF00E5FF), size: 14),
                            SizedBox(width: 4),
                            Text(
                              'Free Account',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // 2. Menu Item: My Account
                _buildMenuItem(
                  icon: Icons.person_outline_rounded,
                  iconColor: const Color(0xFF00E5FF),
                  title: 'My Account',
                  subtitle: 'Manage your profile and preferences',
                  onTap: () => _showAccountInfoDialog(context, user),
                ),
                const SizedBox(height: 10),

                // 3. Highlighted VIP Menu Item: Sound FX & Equalizer (Screen 3 Highlight)
                Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E1B4B), Color(0xFF0F172A)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.6), width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00E5FF).withOpacity(0.15),
                        blurRadius: 14,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const EqualizerScreen()),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        child: Row(
                          children: [
                            Container(
                              width: 42,
                              height: 42,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF7C4DFF), Color(0xFF00E5FF)],
                                ),
                              ),
                              child: const Icon(Icons.graphic_eq_rounded, color: Colors.white, size: 22),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'Sound FX & Equalizer',
                                        style: GoogleFonts.outfit(
                                          color: Colors.white,
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFF00E5FF).withOpacity(0.2),
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        child: const Text(
                                          'VIP',
                                          style: TextStyle(
                                            color: Color(0xFF00E5FF),
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 3),
                                  const Text(
                                    'Bass boost, presets and audio effects',
                                    style: TextStyle(color: Colors.white60, fontSize: 11),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF00E5FF), size: 16),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // 4. Menu Item: My Favourites
                _buildMenuItem(
                  icon: Icons.favorite_outline_rounded,
                  iconColor: const Color(0xFFFF007A),
                  title: 'My Favourites',
                  subtitle: 'Liked music and audio tracks',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Favourites synced with your local library!')),
                    );
                  },
                ),
                const SizedBox(height: 10),

                // 5. Menu Item: Offline Media / Downloads
                _buildMenuItem(
                  icon: Icons.download_rounded,
                  iconColor: const Color(0xFF06B6D4),
                  title: 'Offline Media',
                  subtitle: 'Device music and videos scanner',
                  onTap: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Local device media scanner available in Library & Videos tabs')),
                    );
                  },
                ),
                const SizedBox(height: 10),

                // 6. Menu Item: App Settings
                _buildMenuItem(
                  icon: Icons.settings_outlined,
                  iconColor: const Color(0xFF94A3B8),
                  title: 'App Settings',
                  subtitle: 'Playback, audio effects and language',
                  onTap: () => _showSettingsSheet(context, lang),
                ),
                const SizedBox(height: 10),

                // 7. Menu Item: Share Musixa Player
                _buildMenuItem(
                  icon: Icons.share_outlined,
                  iconColor: const Color(0xFF00E5FF),
                  title: 'Share Musixa Player',
                  subtitle: 'Share Google Play Store link with friends',
                  onTap: () => AppShareService.shareAppApk(),
                ),
                const SizedBox(height: 10),

                // 8. Menu Item: Privacy Policy & Terms
                _buildMenuItem(
                  icon: Icons.privacy_tip_outlined,
                  iconColor: const Color(0xFF10B981),
                  title: 'Privacy Policy & Data Safety',
                  subtitle: 'View permissions, AdMob & data deletion terms',
                  onTap: () => _openPrivacyPolicy(context),
                ),
                const SizedBox(height: 10),

                // 9. Menu Item: About Musixa Player
                _buildMenuItem(
                  icon: Icons.info_outline_rounded,
                  iconColor: const Color(0xFF00E5FF),
                  title: 'About Musixa Player',
                  subtitle: 'App version, license and info',
                  onTap: () => _showAboutDialog(context),
                ),
                const SizedBox(height: 10),

                // 10. Account Session & Mandatory Google Play Account Deletion Controls
                if (user == null)
                  _buildMenuItem(
                    icon: Icons.login_rounded,
                    iconColor: const Color(0xFF00E5FF),
                    title: 'Sign In / Create Account',
                    subtitle: 'Optional profile backup for playlists & favourites',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AuthScreen(
                            onAuthenticated: () {
                              if (context.mounted) Navigator.pop(context);
                            },
                          ),
                        ),
                      );
                    },
                  )
                else ...[
                  _buildMenuItem(
                    icon: Icons.logout_rounded,
                    iconColor: const Color(0xFFF59E0B),
                    title: 'Sign Out',
                    subtitle: 'Sign out of ${user.fullName}',
                    onTap: () => _confirmSignOut(context, backend),
                  ),
                  const SizedBox(height: 10),
                  _buildMenuItem(
                    icon: Icons.delete_forever_rounded,
                    iconColor: const Color(0xFFEF4444),
                    title: 'Delete Account & Data',
                    subtitle: 'Permanently delete your account & saved user data',
                    onTap: () => _confirmDeleteAccount(context, backend),
                  ),
                ],
                const SizedBox(height: 24),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF101726),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.outfit(
                          color: Colors.white,
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: const TextStyle(color: Colors.white54, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios_rounded, color: Colors.white38, size: 14),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAccountInfoDialog(BuildContext context, dynamic user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF131A2A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Account Details',
          style: GoogleFonts.syne(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _dialogRow('Name', user?.fullName ?? 'Musixa User'),
            _dialogRow('User ID', user?.phoneNumber ?? 'Free Account'),
            _dialogRow('Email', user?.email ?? 'user@musixa.app'),
            _dialogRow('Status', 'Active / Pro Enabled'),
          ],
        ),
        actions: [
          if (user != null)
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _confirmDeleteAccount(context, Provider.of<CloudBackendService>(context, listen: false));
              },
              child: const Text('Delete Account', style: TextStyle(color: Color(0xFFEF4444))),
            ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close', style: TextStyle(color: Color(0xFF00E5FF))),
          ),
        ],
      ),
    );
  }

  Widget _dialogRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('$label:', style: const TextStyle(color: Colors.white60, fontSize: 12)),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  void _showSettingsSheet(BuildContext context, LanguageService lang) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF101726),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'App Settings',
              style: GoogleFonts.syne(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.language_rounded, color: Color(0xFF00E5FF)),
              title: const Text('Language (भाषा)', style: TextStyle(color: Colors.white)),
              trailing: TextButton(
                onPressed: () {
                  lang.toggleLanguage();
                  Navigator.pop(ctx);
                },
                child: Text(
                  lang.displayLabel,
                  style: const TextStyle(color: Color(0xFF00E5FF), fontWeight: FontWeight.bold),
                ),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.system_update_rounded, color: Color(0xFF00E5FF)),
              title: const Text('Check for Updates', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(ctx);
                UpdateService.checkForUpdate(context, autoPrompt: false);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openPrivacyPolicy(BuildContext context) async {
    final uri = Uri.parse('https://pub-d4f2e58dc2594d0c8dc1f30bbae4344f.r2.dev/privacy_policy.html');
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        return;
      }
    } catch (_) {}
    if (!context.mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF131A2A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Privacy Policy & Data Safety', style: GoogleFonts.syne(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        content: const SingleChildScrollView(
          child: Text(
            '1. Media Permissions: READ_MEDIA_AUDIO / READ_MEDIA_VIDEO are used strictly to scan and play audio & video stored locally on your device.\n\n'
            '2. Accounts & Deletion: Account registration is optional. Passwords are stored using SHA-256 hashing. You can delete your account and associated data anytime from Profile -> Delete Account & Data, or email support@musixa.app.\n\n'
            '3. Ads: Google AdMob uses device advertising identifiers to display banner and optional rewarded ads.\n\n'
            '4. Copyright / DMCA: Report tracks in-app or contact support@musixa.app for 24-hour removal.',
            style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.45),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close', style: TextStyle(color: Color(0xFF00E5FF))),
          ),
        ],
      ),
    );
  }

  void _confirmSignOut(BuildContext context, CloudBackendService backend) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF131A2A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Sign Out', style: GoogleFonts.syne(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text(
          'Are you sure you want to sign out of your Musixa profile? Offline playback will continue to work.',
          style: TextStyle(color: Colors.white70, fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFF59E0B), foregroundColor: Colors.black),
            onPressed: () async {
              Navigator.pop(ctx);
              await backend.signOut();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Signed out cleanly')),
                );
              }
            },
            child: const Text('Sign Out', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteAccount(BuildContext context, CloudBackendService backend) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF131A2A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete Account & Data?', style: GoogleFonts.syne(color: const Color(0xFFEF4444), fontWeight: FontWeight.bold)),
        content: const Text(
          'This permanently deletes your registered Musixa account profile, credentials, and associated saved preferences from this device. This action cannot be undone.',
          style: TextStyle(color: Colors.white70, fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.white60)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444), foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(ctx);
              await backend.deleteCurrentUserAccount();
              if (context.mounted) {
                await Provider.of<PlayerProvider>(context, listen: false).reloadUserData(null);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Your account and user data have been permanently deleted.')),
                );
              }
            },
            child: const Text('Delete Forever', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _showAboutDialog(BuildContext context) async {
    final ver = await UpdateService.getInstalledVersion();
    if (!context.mounted) return;
    final vName = ver['versionName'] ?? '1.0.0';
    final vCode = ver['versionCode'] ?? 1;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF131A2A),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFF00E5FF), Color(0xFF7C4DFF)]),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.music_note_rounded, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 10),
            Text('About Musixa Player', style: GoogleFonts.syne(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Musixa Player - Pro Audio & Video Player', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(height: 6),
            Text('Version: $vName (Build $vCode • Google Play)', style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 12)),
            const SizedBox(height: 6),
            const Text('High-resolution offline audio player with 10-band equalizer, bass boost, and hardware-accelerated video playback.', style: TextStyle(color: Colors.white60, fontSize: 11)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              UpdateService.checkForUpdate(context, autoPrompt: false);
            },
            child: const Text('Check Update', style: TextStyle(color: Color(0xFF00E5FF))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK', style: TextStyle(color: Colors.white70)),
          ),
        ],
      ),
    );
  }
}
