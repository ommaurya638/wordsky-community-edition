class WordRainProgress {
  final int highestUnlockedLevel;
  final Map<int, int> levelStars; // level -> stars (1..3)
  final Map<int, int> levelHighScores; // level -> score
  final bool soundSfxEnabled;
  final bool musicEnabled;
  final bool hapticsEnabled;

  const WordRainProgress({
    this.highestUnlockedLevel = 1,
    this.levelStars = const {},
    this.levelHighScores = const {},
    this.soundSfxEnabled = true,
    this.musicEnabled = true,
    this.hapticsEnabled = true,
  });

  int get totalStarsEarned => levelStars.entries
      .where((entry) => isLevelUnlocked(entry.key))
      .fold(0, (sum, entry) => sum + entry.value);

  bool isLevelUnlocked(int level) =>
      level >= 1 && level <= highestUnlockedLevel;

  int getStarsForLevel(int level) =>
      isLevelUnlocked(level) ? levelStars[level] ?? 0 : 0;

  int getHighScoreForLevel(int level) =>
      isLevelUnlocked(level) ? levelHighScores[level] ?? 0 : 0;

  WordRainProgress copyWith({
    int? highestUnlockedLevel,
    Map<int, int>? levelStars,
    Map<int, int>? levelHighScores,
    bool? soundSfxEnabled,
    bool? musicEnabled,
    bool? hapticsEnabled,
  }) {
    return WordRainProgress(
      highestUnlockedLevel: highestUnlockedLevel ?? this.highestUnlockedLevel,
      levelStars: levelStars ?? this.levelStars,
      levelHighScores: levelHighScores ?? this.levelHighScores,
      soundSfxEnabled: soundSfxEnabled ?? this.soundSfxEnabled,
      musicEnabled: musicEnabled ?? this.musicEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
    );
  }
}
