import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/constants/app_constants.dart';
import 'data/models/user_profile.dart';
import 'data/models/weight_entry.dart';
import 'data/repositories/profile_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/weight_repository.dart';
import 'features/bmi/viewmodel/bmi_viewmodel.dart';
import 'features/recommendation/viewmodel/recommendation_viewmodel.dart';
import 'features/settings/viewmodel/settings_viewmodel.dart';
import 'features/trend/viewmodel/trend_viewmodel.dart';
import 'providers/nav_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');

  await Hive.initFlutter();
  Hive.registerAdapter(UserProfileAdapter());
  Hive.registerAdapter(WeightEntryAdapter());
  final profileBox = await Hive.openBox<UserProfile>(HiveBoxes.profile);
  final weightBox = await Hive.openBox<WeightEntry>(HiveBoxes.weights);
  final settingsBox = await Hive.openBox<dynamic>(HiveBoxes.settings);

  final profileRepo = ProfileRepository(profileBox);
  final weightRepo = WeightRepository(weightBox);
  final settingsRepo = SettingsRepository(settingsBox);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => NavProvider()),
        ChangeNotifierProvider(
          create: (_) => BmiViewModel(
            profileRepo: profileRepo,
            weightRepo: weightRepo,
            settingsRepo: settingsRepo,
          ),
        ),
        ChangeNotifierProvider(
          create: (ctx) => TrendViewModel(
            bmi: ctx.read<BmiViewModel>(),
            settings: settingsRepo,
          ),
        ),
        ChangeNotifierProvider(
          create: (ctx) => RecommendationViewModel(ctx.read<BmiViewModel>()),
        ),
        ChangeNotifierProvider(
          create: (ctx) => SettingsViewModel(
            bmi: ctx.read<BmiViewModel>(),
            settings: settingsRepo,
          ),
        ),
      ],
      child: const BeratIdealApp(),
    ),
  );
}
