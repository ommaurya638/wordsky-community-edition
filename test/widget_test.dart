import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordsky_community_edition/app/app.dart';
import 'package:wordsky_community_edition/features/games/word_rain/data/repositories/word_rain_repository.dart';

void main() {
  testWidgets('Home shows 5-level community edition with no excluded modules', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [preloadedSharedPreferencesProvider.overrideWithValue(prefs)],
        child: const WordRainApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Level 1 of 5'), findsOneWidget);
    expect(find.text('0 / 15'), findsOneWidget);
    expect(find.text('Play'), findsOneWidget);
    expect(find.text('Levels'), findsOneWidget);
    expect(find.text('Game Modes'), findsNothing);
    expect(find.text('Trophies'), findsNothing);
    expect(find.text('Word Tower'), findsNothing);
  });

  testWidgets('Levels screen displays 5 levels and returns cleanly', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [preloadedSharedPreferencesProvider.overrideWithValue(prefs)],
        child: const WordRainApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    await tester.tap(find.text('Levels'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('FRUITS'), findsOneWidget);
    expect(find.text('KITCHEN ITEMS'), findsOneWidget);
    expect(find.text('0 / 15'), findsOneWidget);

    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Level 1 of 5'), findsOneWidget);
  });

  testWidgets('Settings sheet opens with audio and legal entries', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [preloadedSharedPreferencesProvider.overrideWithValue(prefs)],
        child: const WordRainApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('WordSky Community Edition • v1.0.0'), findsOneWidget);
    expect(find.text('Privacy Notice'), findsOneWidget);
    expect(find.text('Terms of Use'), findsOneWidget);
    expect(find.text('Open Source Licenses'), findsOneWidget);
    expect(find.text('Reset Game Progress'), findsOneWidget);
    expect(find.text('Legacy Account Deletion'), findsNothing);
  });
}
