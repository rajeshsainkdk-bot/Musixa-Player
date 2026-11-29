import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../widgets/mini_player.dart';
import '../services/update_service.dart';
import '../services/language_service.dart';
import '../services/intent_service.dart';
import 'home_screen.dart';
import 'videos_screen.dart';
import 'equalizer_screen.dart';
import 'library_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({Key? key}) : super(key: key);

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> with WidgetsBindingObserver {
  int _currentIndex = 0;
  final Set<int> _loadedTabs = {0}; // Lazy load tabs on demand for peak performance

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      UpdateService.checkForUpdate(context, autoPrompt: true);
      IntentService.checkInitialMedia(context);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      UpdateService.checkForUpdate(context, autoPrompt: true);
    }
  }

  Widget _getScreen(int index) {
    if (!_loadedTabs.contains(index)) {
      return const SizedBox.shrink();
    }
    switch (index) {
      case 0:
        return const HomeScreen();
      case 1:
        return const VideosScreen();
      case 2:
        return const EqualizerScreen();
      case 3:
        return const LibraryScreen();
      default:
        return const HomeScreen();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LanguageService(),
      builder: (context, _) {
        final lang = LanguageService();
        return Scaffold(
          backgroundColor: AppColors.background,
          body: Stack(
            children: [
              // Active Tab Screen with Instant Lazy Loading
              IndexedStack(
                index: _currentIndex,
                children: [
                  _getScreen(0),
                  _getScreen(1),
                  _getScreen(2),
                  _getScreen(3),
                ],
              ),

              // Floating Persistent MiniPlayer above navigation bar
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: MiniPlayer(),
              ),
            ],
          ),
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              border: Border(
                top: BorderSide(
                  color: Colors.white.withOpacity(0.06),
                  width: 1,
                ),
              ),
            ),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (index) {
                setState(() {
                  _loadedTabs.add(index);
                  _currentIndex = index;
                });
              },
              backgroundColor: Colors.transparent,
              elevation: 0,
              type: BottomNavigationBarType.fixed,
              selectedItemColor: AppColors.accentCyan,
              unselectedItemColor: AppColors.textMuted,
              selectedFontSize: 11,
              unselectedFontSize: 11,
              items: [
                BottomNavigationBarItem(
                  icon: const Icon(Icons.explore_rounded),
                  activeIcon: const Icon(Icons.explore_rounded, color: AppColors.accentCyan),
                  label: lang.isHindi ? 'डिस्कवर' : 'Discover',
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.video_library_rounded),
                  activeIcon: const Icon(Icons.video_library_rounded, color: AppColors.accentCyan),
                  label: lang.t('nav_videos'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.graphic_eq_rounded),
                  activeIcon: const Icon(Icons.graphic_eq_rounded, color: AppColors.accentCyan),
                  label: lang.t('nav_sound_fx'),
                ),
                BottomNavigationBarItem(
                  icon: const Icon(Icons.library_music_rounded),
                  activeIcon: const Icon(Icons.library_music_rounded, color: AppColors.accentCyan),
                  label: lang.t('nav_library'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
