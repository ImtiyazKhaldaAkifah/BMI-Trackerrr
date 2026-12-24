import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'data/models/user_profile.dart';
import 'data/models/weight_entry.dart';
import 'data/repositories/profile_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/supabase_data_repository.dart';
import 'data/repositories/weight_repository.dart';
import 'data/services/local_notification_service.dart';
import 'features/bmi/viewmodel/bmi_viewmodel.dart';
import 'features/recommendation/viewmodel/recommendation_viewmodel.dart';
import 'features/settings/viewmodel/settings_viewmodel.dart';
import 'features/trend/viewmodel/trend_viewmodel.dart';
import 'providers/nav_provider.dart';

class AppUserScope extends StatefulWidget {
  const AppUserScope({required this.userId, required this.child, super.key});

  final String userId;
  final Widget child;

  @override
  State<AppUserScope> createState() => _AppUserScopeState();
}

class _AppUserScopeState extends State<AppUserScope> {
  late Future<_UserRepositories> _repositories;

  @override
  void initState() {
    super.initState();
    _repositories = _openRepositories(widget.userId);
  }

  @override
  void didUpdateWidget(covariant AppUserScope oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.userId != widget.userId) {
      _repositories = _openRepositories(widget.userId);
    }
  }

  Future<_UserRepositories> _openRepositories(String userId) async {
    final profileBox = await Hive.openBox<UserProfile>(
      '${HiveBoxes.profile}_$userId',
    );
    final weightBox = await Hive.openBox<WeightEntry>(
      '${HiveBoxes.weights}_$userId',
    );
    final settingsBox = await Hive.openBox<dynamic>(
      '${HiveBoxes.settings}_$userId',
    );
    final profileRepository = ProfileRepository(profileBox);
    final weightRepository = WeightRepository(weightBox);
    final settingsRepository = SettingsRepository(settingsBox);
    final cloudRepository = SupabaseDataRepository(
      client: Supabase.instance.client,
      userId: userId,
    );
    await cloudRepository.synchronize(
      profiles: profileRepository,
      weights: weightRepository,
    );
    return _UserRepositories(
      profile: profileRepository,
      weights: weightRepository,
      settings: settingsRepository,
      cloud: cloudRepository,
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_UserRepositories>(
      future: _repositories,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Gagal memuat data akun: ${snapshot.error}',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => setState(
                          () =>
                              _repositories = _openRepositories(widget.userId),
                        ),
                        child: const Text('Coba lagi'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }
        if (!snapshot.hasData) {
          return MaterialApp(
            theme: AppTheme.light(),
            home: const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        final repositories = snapshot.data!;
        return MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => NavProvider()),
            ChangeNotifierProvider(
              create: (_) => BmiViewModel(
                profileRepo: repositories.profile,
                weightRepo: repositories.weights,
                settingsRepo: repositories.settings,
                cloudRepo: repositories.cloud,
              ),
            ),
            ChangeNotifierProvider(
              create: (context) => TrendViewModel(
                bmi: context.read<BmiViewModel>(),
                settings: repositories.settings,
              ),
            ),
            ChangeNotifierProvider(
              create: (context) =>
                  RecommendationViewModel(context.read<BmiViewModel>()),
            ),
            ChangeNotifierProvider(
              create: (context) => SettingsViewModel(
                bmi: context.read<BmiViewModel>(),
                settings: repositories.settings,
                notifications: LocalNotificationService.instance,
              ),
            ),
          ],
          child: widget.child,
        );
      },
    );
  }
}

class _UserRepositories {
  const _UserRepositories({
    required this.profile,
    required this.weights,
    required this.settings,
    required this.cloud,
  });

  final ProfileRepository profile;
  final WeightRepository weights;
  final SettingsRepository settings;
  final SupabaseDataRepository cloud;
}
