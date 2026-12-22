import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/env/app_env.dart';
import 'core/storage/local_storage_service.dart';
import 'core/theme/theme_provider.dart';
import 'core/utils/app_logger.dart';
import 'features/games/word_rain/data/repositories/word_rain_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Enforce system UI overlay style matching Word Rain sunlit arcade theme
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0xFFFAF6EE),
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize local preferences for instant level unlocking & audio settings
  final sharedPreferences = await SharedPreferences.getInstance();

  final config = kReleaseMode
      ? AppConfig.production()
      : AppConfig.development();
  AppLogger.configure(enableDebug: config.enableDebugLogs);
  AppLogger.info(
    'Initializing WordSky Community Edition (${config.environment.name})',
    'Main',
  );

  runApp(
    ProviderScope(
      overrides: [
        localStorageServiceProvider.overrideWith(
          (_) => LocalStorageServiceImpl(sharedPreferences),
        ),
        preloadedSharedPreferencesProvider.overrideWithValue(sharedPreferences),
        sharedPreferencesProvider.overrideWith((ref) => sharedPreferences),
      ],
      child: const WordRainApp(),
    ),
  );
}
