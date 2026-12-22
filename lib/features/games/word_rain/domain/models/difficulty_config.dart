/// Straightforward linear difficulty progression for the 5 community levels.
class DifficultyConfig {
  final int levelNumber;
  final double baseSpeed;
  final int spawnIntervalMs;
  final int maxSimultaneousWords;
  final double correctRatio;
  final int timeLimitSeconds;
  final int initialLives;
  final String tierLabel;

  const DifficultyConfig({
    required this.levelNumber,
    required this.baseSpeed,
    required this.spawnIntervalMs,
    required this.maxSimultaneousWords,
    required this.correctRatio,
    required this.timeLimitSeconds,
    required this.initialLives,
    required this.tierLabel,
  });

  factory DifficultyConfig.forLevel(int level) {
    final safe = level.clamp(1, 5);
    final step = safe - 1; // 0..4
    return DifficultyConfig(
      levelNumber: safe,
      baseSpeed: 120.0 + step * 18.0,
      spawnIntervalMs: 1200 - step * 90,
      maxSimultaneousWords: 4 + (step >= 2 ? 1 : 0) + (step >= 4 ? 1 : 0),
      correctRatio: 0.55,
      timeLimitSeconds: 45,
      initialLives: 5,
      tierLabel: safe <= 2 ? 'Starter' : safe <= 4 ? 'Easy' : 'Warm-Up',
    );
  }
}
