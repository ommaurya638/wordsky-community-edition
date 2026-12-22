import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_strings.dart';
import '../core/constants/wr_theme.dart';
import '../core/theme/app_theme.dart';
import '../features/games/word_rain/presentation/controllers/word_rain_progress_controller.dart';
import '../routes/app_router.dart';

class WordRainApp extends ConsumerWidget {
  const WordRainApp({super.key});

  static final _theme = _buildTheme();

  static ThemeData _buildTheme() {
    final base = AppTheme.lightTheme;
    return base.copyWith(textTheme: base.textTheme.apply(fontFamily: 'Nunito'));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: _theme,
      themeMode: ThemeMode.light,
      routerConfig: router,
      builder: (_, child) => Consumer(
        child: child,
        builder: (_, ref, child) => WRHaptics(
          enabled: ref.watch(
            wordRainProgressProvider.select(
              (progress) => progress.hapticsEnabled,
            ),
          ),
          child: child!,
        ),
      ),
    );
  }
}
