import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/models/word_rain_level.dart';
import '../../domain/models/word_rain_progress.dart';
import '../levels/word_rain_levels.dart';

class WordRainRepository {
  static const String _keyUnlockedLevel = 'word_rain_unlocked_level';
  static const String _keyStarsMap = 'word_rain_stars_map';
  static const String _keyScoresMap = 'word_rain_scores_map';
  static const String _keySoundSfx = 'word_rain_sound_sfx';
  static const String _keyMusic = 'word_rain_music';
  static const String _keyHaptics = 'word_rain_haptics';
  static const int _maxStoredScore = 0x7fffffff;
  static const int _maxLevelMapLength = 4 * 1024;

  final SharedPreferences? prefs;
  Future<void> _pendingWrite = Future.value();

  WordRainRepository({this.prefs});

  List<WordRainLevel> getAllLevels() => WordRainLevels.allLevels;

  WordRainLevel getLevel(int levelNumber) =>
      WordRainLevels.getLevel(levelNumber);

  int get totalLevelsCount => WordRainLevels.count;

  WordRainProgress loadProgress() {
    final unlocked = prefs?.get(_keyUnlockedLevel);
    final stars = _loadLevelValues(_keyStarsMap, maximum: 3);
    final scores = _loadLevelValues(_keyScoresMap, maximum: _maxStoredScore);
    return WordRainProgress(
      highestUnlockedLevel:
          unlocked is int && unlocked >= 1 && unlocked <= totalLevelsCount
          ? unlocked
          : _recoverUnlockedLevel(stars, scores),
      levelStars: stars,
      levelHighScores: scores,
      soundSfxEnabled: _readToggle(_keySoundSfx),
      musicEnabled: _readToggle(_keyMusic),
      hapticsEnabled: _readToggle(_keyHaptics),
    );
  }

  bool _readToggle(String key) => prefs?.get(key) != false;

  int _recoverUnlockedLevel(Map<int, int> stars, Map<int, int> scores) {
    var level = 1;
    while (level < totalLevelsCount &&
        (stars[level] ?? 0) > 0 &&
        (scores[level] ?? 0) > 0) {
      level++;
    }
    return level;
  }

  Map<int, int> _loadLevelValues(String key, {required int maximum}) {
    final data = prefs?.get(key);
    if (data is! String || data.length > _maxLevelMapLength) return const {};
    try {
      final decoded = jsonDecode(data);
      if (decoded is! Map<String, dynamic>) return const {};
      final values = <int, int>{};
      for (final entry in decoded.entries) {
        if (entry.key.length > 2) continue;
        final level = int.tryParse(entry.key);
        final value = entry.value;
        if (level != null &&
            level >= 1 &&
            level <= totalLevelsCount &&
            entry.key == '$level' &&
            value is int &&
            value >= 0 &&
            value <= maximum) {
          values[level] = value;
        }
      }
      return values;
    } on FormatException {
      return const {};
    }
  }

  Future<T> _serialize<T>(Future<T> Function() write) {
    final next = _pendingWrite.then((_) => write());
    _pendingWrite = next.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return next;
  }

  Future<void> _persist(Future<bool> write) async {
    try {
      if (await write) return;
    } catch (_) {
      await _reloadPreferences();
      rethrow;
    }
    await _reloadPreferences();
    throw StateError('WordSky Community Edition preferences write failed.');
  }

  Future<void> _reloadPreferences() async {
    try {
      await prefs?.reload();
    } catch (_) {
      // Preserve the original write error when reload also fails.
    }
  }

  Future<WordRainProgress> saveLevelResult({
    required int levelNumber,
    required int score,
    required int stars,
  }) => _serialize(() async {
    final current = loadProgress();
    if (levelNumber > totalLevelsCount ||
        !current.isLevelUnlocked(levelNumber) ||
        stars < 1 ||
        stars > 3 ||
        score < 0 ||
        score > _maxStoredScore) {
      return current;
    }

    final starsImproved = stars > current.getStarsForLevel(levelNumber);
    final scoreImproved = score > current.getHighScoreForLevel(levelNumber);
    final nextStars = starsImproved
        ? {...current.levelStars, levelNumber: stars}
        : current.levelStars;
    final nextScores = scoreImproved
        ? {...current.levelHighScores, levelNumber: score}
        : current.levelHighScores;
    final unlocksNext =
        levelNumber == current.highestUnlockedLevel &&
        levelNumber < totalLevelsCount;

    final p = prefs;
    if (p != null) {
      if (p.get(_keyUnlockedLevel) != current.highestUnlockedLevel) {
        await _persist(
          p.setInt(_keyUnlockedLevel, current.highestUnlockedLevel),
        );
      }
      if (starsImproved) {
        await _persist(p.setString(_keyStarsMap, _encodeLevels(nextStars)));
      }
      if (scoreImproved) {
        await _persist(p.setString(_keyScoresMap, _encodeLevels(nextScores)));
      }
      if (unlocksNext) {
        await _persist(p.setInt(_keyUnlockedLevel, levelNumber + 1));
      }
    }
    return current.copyWith(
      highestUnlockedLevel: unlocksNext ? levelNumber + 1 : null,
      levelStars: nextStars,
      levelHighScores: nextScores,
    );
  });

  String _encodeLevels(Map<int, int> values) =>
      jsonEncode(values.map((level, value) => MapEntry('$level', value)));

  Future<void> setSoundSfx(bool enabled) => _setToggle(_keySoundSfx, enabled);
  Future<void> setMusic(bool enabled) => _setToggle(_keyMusic, enabled);
  Future<void> setHaptics(bool enabled) => _setToggle(_keyHaptics, enabled);

  Future<void> _setToggle(String key, bool enabled) => _serialize(() async {
    final p = prefs;
    if (p != null && _readToggle(key) != enabled) {
      await _persist(p.setBool(key, enabled));
    }
  });

  Future<WordRainProgress> resetProgress() => _serialize(() async {
    final p = prefs;
    if (p != null) {
      for (final key in [_keyScoresMap, _keyStarsMap, _keyUnlockedLevel]) {
        if (p.containsKey(key)) await _persist(p.remove(key));
      }
    }
    return loadProgress();
  });
}

/// Synchronous handle set by [main] after awaiting SharedPreferences.
final preloadedSharedPreferencesProvider = Provider<SharedPreferences?>(
  (ref) => null,
);

final sharedPreferencesProvider = FutureProvider<SharedPreferences>((
  ref,
) async {
  return await SharedPreferences.getInstance();
});

final wordRainRepositoryProvider = Provider<WordRainRepository>((ref) {
  final prefs =
      ref.watch(preloadedSharedPreferencesProvider) ??
      ref.watch(sharedPreferencesProvider).valueOrNull;
  return WordRainRepository(prefs: prefs);
});
