import 'package:flutter_test/flutter_test.dart';
import 'package:wordsky_community_edition/features/games/word_rain/data/levels/word_rain_levels.dart';
import 'package:wordsky_community_edition/features/games/word_rain/domain/enums/world_theme.dart';
import 'package:wordsky_community_edition/features/games/word_rain/domain/models/difficulty_config.dart';

void main() {
  test('Community edition ships exactly 5 garden levels', () {
    expect(WordRainLevels.count, 5);
    expect(WordRainLevels.allLevels.length, 5);
    expect(WorldTheme.values, [WorldTheme.garden]);

    for (var i = 1; i <= 5; i++) {
      final level = WordRainLevels.getLevel(i);
      expect(level.levelNumber, i);
      expect(level.theme, WorldTheme.garden);
      expect(level.correctWords.length, greaterThanOrEqualTo(12));
      expect(level.distractorWords.length, greaterThanOrEqualTo(10));
      expect(
        level.correctWords.map((w) => w.toLowerCase()).toSet().length,
        level.correctWords.length,
        reason: 'Duplicate correct word in level $i',
      );
      expect(
        level.distractorWords.map((w) => w.toLowerCase()).toSet().length,
        level.distractorWords.length,
        reason: 'Duplicate distractor word in level $i',
      );
      final overlap = level.correctWords
          .map((w) => w.toLowerCase())
          .toSet()
          .intersection(level.distractorWords.map((w) => w.toLowerCase()).toSet());
      expect(overlap, isEmpty, reason: 'Word overlap in level $i: $overlap');
    }
  });

  test('Out-of-range level requests clamp safely to level 1', () {
    expect(WordRainLevels.getLevel(0).levelNumber, 1);
    expect(WordRainLevels.getLevel(6).levelNumber, 1);
    expect(WordRainLevels.getLevel(100).levelNumber, 1);
  });

  test('Difficulty increases smoothly across levels 1 to 5', () {
    final configs = List.generate(5, (i) => DifficultyConfig.forLevel(i + 1));
    for (var i = 1; i < configs.length; i++) {
      expect(configs[i].baseSpeed, greaterThan(configs[i - 1].baseSpeed));
      expect(
        configs[i].spawnIntervalMs,
        lessThan(configs[i - 1].spawnIntervalMs),
      );
      expect(
        configs[i].maxSimultaneousWords,
        greaterThanOrEqualTo(configs[i - 1].maxSimultaneousWords),
      );
    }
  });
}
