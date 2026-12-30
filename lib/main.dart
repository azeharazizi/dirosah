import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/constants/dirosah_colors.dart';
import 'core/state/dirosah_state.dart';
import 'features/habits/habits_screen.dart';
import 'features/home/home_screen.dart';
import 'features/planner/planner_screen.dart';
import 'features/prayer/prayer_screen.dart';
import 'features/profile/profile_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DirosahApp());
}

class DirosahApp extends StatelessWidget {
  const DirosahApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dirosah - Pendamping Ibadah Harian',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: DirosahColors.fontSans,
        scaffoldBackgroundColor: DirosahColors.ivoryBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: DirosahColors.primaryGreen,
          primary: DirosahColors.primaryGreen,
          secondary: DirosahColors.goldAccent,
          surface: DirosahColors.cardBg,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: DirosahColors.ivoryBg,
          foregroundColor: DirosahColors.textPrimary,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontFamily: DirosahColors.fontSans,
            color: DirosahColors.textPrimary,
            fontWeight: FontWeight.w800,
            fontSize: 19,
            letterSpacing: -0.3,
          ),
        ),
      ),
      home: const MainNavigationScreen(),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    DirosahState().startLiveTimer();
  }

  @override
  void dispose() {
    DirosahState().stopLiveTimer();
    super.dispose();
  }

  void _onTabTapped(int index) {
    if (_currentIndex == index) return;
    HapticFeedback.selectionClick();
    setState(() {
      _currentIndex = index;
    });
  }

  static const List<Alignment> _tabAlignments = [
    Alignment(-1.0, 0.0),
    Alignment(-0.5, 0.0),
    Alignment(0.0, 0.0),
    Alignment(0.5, 0.0),
    Alignment(1.0, 0.0),
  ];

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(onNavigateToTab: _onTabTapped),
      const PrayerScreen(),
      const HabitsScreen(),
      const PlannerScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: List.generate(screens.length, (index) {
          final isActive = index == _currentIndex;
          final dx = isActive
              ? 0.0
              : (index < _currentIndex ? -0.022 : 0.022);

          return IgnorePointer(
            ignoring: !isActive,
            child: AnimatedOpacity(
              opacity: isActive ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              child: AnimatedSlide(
                offset: Offset(dx, 0),
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                child: screens[index],
              ),
            ),
          );
        }),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(left: 16, right: 16, bottom: 14),
          child: Container(
            height: 70,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(35),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.09),
                  blurRadius: 28,
                  offset: const Offset(0, 12),
                ),
                BoxShadow(
                  color: DirosahColors.primaryGreen.withValues(alpha: 0.07),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(35),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCFAF5).withValues(alpha: 0.84),
                    borderRadius: BorderRadius.circular(35),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.88),
                      width: 1.4,
                    ),
                  ),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final pillWidth = constraints.maxWidth / 5;
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          // Kapsul indikator yang meluncur halus antar tab
                          AnimatedAlign(
                            alignment: _tabAlignments[_currentIndex],
                            duration: const Duration(milliseconds: 320),
                            curve: Curves.easeOutCubic,
                            child: Container(
                              width: pillWidth,
                              height: double.infinity,
                              decoration: BoxDecoration(
                                color: DirosahColors.primaryGreen
                                    .withValues(alpha: 0.11),
                                borderRadius: BorderRadius.circular(26),
                                border: Border.all(
                                  color: DirosahColors.primaryGreen
                                      .withValues(alpha: 0.12),
                                  width: 1,
                                ),
                              ),
                            ),
                          ),

                          // Item Navigasi
                          Row(
                            children: [
                              _buildNavItem(
                                index: 0,
                                icon: Icons.home_outlined,
                                activeIcon: Icons.home_rounded,
                                label: 'Beranda',
                              ),
                              _buildNavItem(
                                index: 1,
                                icon: Icons.access_time_rounded,
                                activeIcon: Icons.access_time_filled_rounded,
                                label: 'Sholat',
                              ),
                              _buildNavItem(
                                index: 2,
                                icon: Icons.task_alt_outlined,
                                activeIcon: Icons.task_alt_rounded,
                                label: 'Mutaba\'ah',
                              ),
                              _buildNavItem(
                                index: 3,
                                icon: Icons.mosque_outlined,
                                activeIcon: Icons.mosque_rounded,
                                label: 'Rencana',
                              ),
                              _buildNavItem(
                                index: 4,
                                icon: Icons.person_outline_rounded,
                                activeIcon: Icons.person_rounded,
                                label: 'Profil',
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    final isSelected = _currentIndex == index;

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _onTabTapped(index),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: isSelected ? 1.08 : 1.0,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutBack,
              child: Icon(
                isSelected ? activeIcon : icon,
                color: isSelected
                    ? DirosahColors.primaryGreen
                    : DirosahColors.textSecondary.withValues(alpha: 0.78),
                size: 21,
              ),
            ),
            const SizedBox(height: 2),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontFamily: DirosahColors.fontSans,
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected
                    ? DirosahColors.primaryGreen
                    : DirosahColors.textSecondary.withValues(alpha: 0.82),
                letterSpacing: isSelected ? 0.1 : 0,
              ),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(height: 2),
            AnimatedContainer(
              duration: const Duration(milliseconds: 240),
              curve: Curves.easeOutCubic,
              width: isSelected ? 12 : 0,
              height: 2.5,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                color: DirosahColors.goldAccent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
