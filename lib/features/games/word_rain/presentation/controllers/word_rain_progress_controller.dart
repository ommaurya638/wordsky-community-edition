import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/utils/app_logger.dart';
import '../../data/repositories/word_rain_repository.dart';
import '../../domain/models/word_rain_progress.dart';

enum _FeedbackSetting { sound, music, haptics }

class WordRainProgressNotifier extends StateNotifier<WordRainProgress> {
  final WordRainRepository _repository;
  final _settingRevisions = <_FeedbackSetting, int>{};

  WordRainProgressNotifier(this._repository)
    : super(_repository.loadProgress());

  void refresh() {
    state = _repository.loadProgress();
  }

  Future<void> completeLevel({
    required int levelNumber,
    required int score,
    required int stars,
  }) async {
    final updated = await _repository.saveLevelResult(
      levelNumber: levelNumber,
      score: score,
      stars: stars,
    );
    _applyProgress(updated);
  }

  void _applyProgress(WordRainProgress updated) {
    if (!mounted) return;
    state = state.copyWith(
      highestUnlockedLevel: updated.highestUnlockedLevel,
      levelStars: updated.levelStars,
      levelHighScores: updated.levelHighScores,
    );
  }

  Future<void> toggleSfx() => _toggle(_FeedbackSetting.sound);

  Future<void> toggleMusic() => _toggle(_FeedbackSetting.music);

  Future<void> toggleHaptics() => _toggle(_FeedbackSetting.haptics);

  Future<void> _toggle(_FeedbackSetting setting) async {
    final revision = (_settingRevisions[setting] ?? 0) + 1;
    _settingRevisions[setting] = revision;
    final (enabled, save) = switch (setting) {
      _FeedbackSetting.sound => (
        !state.soundSfxEnabled,
        _repository.setSoundSfx,
      ),
      _FeedbackSetting.music => (!state.musicEnabled, _repository.setMusic),
      _FeedbackSetting.haptics => (
        !state.hapticsEnabled,
        _repository.setHaptics,
      ),
    };
    _applySetting(setting, enabled);
    try {
      await save(enabled);
    } catch (error) {
      AppLogger.warn(
        'Could not save an audio or haptic setting (${error.runtimeType}).',
        'Progress',
      );
      if (!mounted || _settingRevisions[setting] != revision) return;
      final saved = _repository.loadProgress();
      _applySetting(setting, switch (setting) {
        _FeedbackSetting.sound => saved.soundSfxEnabled,
        _FeedbackSetting.music => saved.musicEnabled,
        _FeedbackSetting.haptics => saved.hapticsEnabled,
      });
    }
  }

  void _applySetting(_FeedbackSetting setting, bool enabled) {
    state = switch (setting) {
      _FeedbackSetting.sound => state.copyWith(soundSfxEnabled: enabled),
      _FeedbackSetting.music => state.copyWith(musicEnabled: enabled),
      _FeedbackSetting.haptics => state.copyWith(hapticsEnabled: enabled),
    };
  }

  Future<void> resetProgress() async {
    try {
      _applyProgress(await _repository.resetProgress());
    } catch (error) {
      AppLogger.warn(
        'Could not reset progress (${error.runtimeType}).',
        'Progress',
      );
      if (mounted) _applyProgress(_repository.loadProgress());
    }
  }
}

final wordRainProgressProvider =
    StateNotifierProvider<WordRainProgressNotifier, WordRainProgress>((ref) {
      final repo = ref.watch(wordRainRepositoryProvider);
      return WordRainProgressNotifier(repo);
    });
