import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordsky_community_edition/features/games/word_rain/data/repositories/word_rain_repository.dart';

void main() {
  test('Persists progress strictly within levels 1 to 5 and resets cleanly', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = WordRainRepository(prefs: prefs);

    expect(repo.totalLevelsCount, 5);
    expect(repo.loadProgress().highestUnlockedLevel, 1);

    final afterL1 = await repo.saveLevelResult(
      levelNumber: 1,
      score: 360,
      stars: 3,
    );
    expect(afterL1.highestUnlockedLevel, 2);
    expect(afterL1.getStarsForLevel(1), 3);
    expect(afterL1.getHighScoreForLevel(1), 360);

    // Rejects levels outside the 5-level community edition
    final ignored = await repo.saveLevelResult(
      levelNumber: 6,
      score: 999,
      stars: 3,
    );
    expect(ignored.highestUnlockedLevel, 2);
    expect(ignored.getHighScoreForLevel(6), 0);

    // Rejects unlocked out-of-range stored data on load
    await prefs.setInt('word_rain_unlocked_level', 50);
    final loaded = repo.loadProgress();
    expect(loaded.highestUnlockedLevel, 2);

    final reset = await repo.resetProgress();
    expect(reset.highestUnlockedLevel, 1);
    expect(reset.totalStarsEarned, 0);
  });

  test('Persists sound, music, and haptic toggles independently', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = WordRainRepository(prefs: prefs);

    await repo.setSoundSfx(false);
    await repo.setMusic(false);
    await repo.setHaptics(false);
    final progress = repo.loadProgress();
    expect(progress.soundSfxEnabled, isFalse);
    expect(progress.musicEnabled, isFalse);
    expect(progress.hapticsEnabled, isFalse);
  });
}
