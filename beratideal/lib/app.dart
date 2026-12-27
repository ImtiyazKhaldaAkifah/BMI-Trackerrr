import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'app_user_scope.dart';
import 'core/config/supabase_config.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/view/auth_gate.dart';
import 'features/auth/view/auth_page.dart';
import 'features/auth/view/supabase_setup_page.dart';
import 'features/bmi/view/dashboard_page.dart';
import 'features/bmi/view/onboarding_page.dart';
import 'features/bmi/view/splash_page.dart';
import 'features/bmi/viewmodel/bmi_viewmodel.dart';
import 'features/recommendation/view/recommendation_page.dart';
import 'features/settings/view/settings_page.dart';
import 'features/trend/view/trend_page.dart';
import 'providers/nav_provider.dart';

class BeratIdealApp extends StatelessWidget {
  const BeratIdealApp({super.key});

  @override
  Widget build(BuildContext context) {
    if (!SupabaseConfig.isConfigured) return const SupabaseSetupPage();

    return AuthGate(
      unauthenticatedBuilder: (_) => _materialApp(home: const AuthPage()),
      authenticatedBuilder: (_, userId) => AppUserScope(
        userId: userId,
        child: _materialApp(home: const AppRoot()),
      ),
    );
  }

  Widget _materialApp({required Widget home}) {
    return MaterialApp(
      title: AppTexts.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      locale: const Locale('id', 'ID'),
      supportedLocales: const [Locale('id', 'ID'), Locale('en', 'US')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: home,
    );
  }
}

/// Splash -> Onboarding (jika belum ada profil) atau Beranda.
class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) setState(() => _showSplash = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasProfile = context.select<BmiViewModel, bool>(
      (vm) => vm.hasProfile,
    );

    final Widget page;
    if (_showSplash) {
      page = const SplashPage(key: ValueKey('splash'));
    } else if (hasProfile) {
      page = const HomeShell(key: ValueKey('home'));
    } else {
      page = const OnboardingPage(key: ValueKey('onboarding'));
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      child: page,
    );
  }
}

class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  static const _pages = [
    DashboardPage(),
    TrendPage(),
    RecommendationPage(),
    SettingsPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavProvider>();

    return LayoutBuilder(
      builder: (context, constraints) {
        final content = IndexedStack(index: nav.index, children: _pages);

        // Layar lebar (tablet / landscape): navigation rail di sisi kiri.
        if (constraints.maxWidth >= 600) {
          return Scaffold(
            body: Row(
              children: [
                _HomeNavigationRail(
                  currentIndex: nav.index,
                  onTap: nav.setIndex,
                ),
                const VerticalDivider(width: 1),
                Expanded(child: content),
              ],
            ),
          );
        }

        // Layar sempit (ponsel): bottom navigation.
        return Scaffold(
          body: content,
          bottomNavigationBar: _CustomBottomNavigation(
            currentIndex: nav.index,
            onTap: nav.setIndex,
          ),
        );
      },
    );
  }
}

class _HomeNavigationRail extends StatelessWidget {
  const _HomeNavigationRail({required this.currentIndex, required this.onTap});

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return NavigationRail(
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      labelType: NavigationRailLabelType.all,
      destinations: const [
        NavigationRailDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: Text('Beranda'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.show_chart),
          selectedIcon: Icon(Icons.show_chart),
          label: Text('Tren'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.lightbulb_outline),
          selectedIcon: Icon(Icons.lightbulb),
          label: Text('Saran'),
        ),
        NavigationRailDestination(
          icon: Icon(Icons.settings_outlined),
          selectedIcon: Icon(Icons.settings),
          label: Text('Pengaturan'),
        ),
      ],
    );
  }
}

class _CustomBottomNavigation extends StatelessWidget {
  const _CustomBottomNavigation({
    required this.currentIndex,
    required this.onTap,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.home_outlined, Icons.home, 'Beranda'),
      (Icons.show_chart, Icons.show_chart, 'Tren'),
      (Icons.lightbulb_outline, Icons.lightbulb, 'Saran'),
      (Icons.settings_outlined, Icons.settings, 'Pengaturan'),
    ];

    return Material(
      color: Colors.white,
      elevation: 8,
      shadowColor: const Color(0x220F2D3D),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 72,
          child: Row(
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: InkWell(
                    onTap: () => onTap(i),
                    splashColor: AppColors.appBar,
                    highlightColor: Colors.transparent,
                    child: Center(
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutCubic,
                        width: currentIndex == i ? 76 : 64,
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: currentIndex == i
                              ? AppColors.appBar
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(26),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedScale(
                              scale: currentIndex == i ? 1.08 : 1,
                              duration: const Duration(milliseconds: 220),
                              curve: Curves.easeOutBack,
                              child: Icon(
                                currentIndex == i ? items[i].$2 : items[i].$1,
                                size: 24,
                                color: currentIndex == i
                                    ? AppColors.primary
                                    : AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              items[i].$3,
                              maxLines: 1,
                              overflow: TextOverflow.visible,
                              style: TextStyle(
                                fontSize: 11,
                                height: 1,
                                fontWeight: currentIndex == i
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: currentIndex == i
                                    ? AppColors.primary
                                    : AppColors.textDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
