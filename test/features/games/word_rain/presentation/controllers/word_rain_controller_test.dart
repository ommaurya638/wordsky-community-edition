import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:wordsky_community_edition/features/games/word_rain/data/levels/word_rain_levels.dart';
import 'package:wordsky_community_edition/features/games/word_rain/presentation/audio/word_rain_audio_service.dart';
import 'package:wordsky_community_edition/features/games/word_rain/presentation/controllers/word_rain_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  WordRainController makeController(int levelNumber) {
    final audio = WordRainAudioService(sfxEnabled: false, musicEnabled: false);
    final controller = WordRainController(
      level: WordRainLevels.getLevel(levelNumber),
      audioService: audio,
      wordRandom: math.Random(42),
    );
    addTearDown(() {
      controller.dispose();
      audio.dispose();
    });
    return controller;
  }

  test('Countdown transitions cleanly to playing with initial words', () {
    final controller = makeController(1);
    expect(controller.state.status, GameStatus.countdown);
    controller.update(2.1);
    expect(controller.state.status, GameStatus.playing);
    expect(controller.state.activeWords.length, 3);
  });

  test('Correct taps award combo score and reach victory', () {
    final controller = makeController(1);
    controller.update(2.1);
    var safety = 0;
    while (controller.state.status == GameStatus.playing && safety < 200) {
      final targets = controller.state.activeWords
          .where((w) => w.isCorrect && !w.isTapped)
          .toList();
      for (final word in targets) {
        controller.handleTapWord(word);
        if (controller.state.status != GameStatus.playing) break;
      }
      if (controller.state.status == GameStatus.playing) {
        controller.update(0.25);
      }
      safety++;
    }
    expect(controller.state.status, GameStatus.won);
    expect(controller.state.score, greaterThan(0));
    expect(controller.state.starsEarned, inInclusiveRange(1, 3));
  });

  test('Wrong taps deduct lives and trigger game over at zero', () {
    final controller = makeController(1);
    controller.update(2.1);
    var safety = 0;
    while (controller.state.status == GameStatus.playing && safety < 200) {
      final wrong = controller.state.activeWords
          .where((w) => !w.isCorrect && !w.isTapped)
          .toList();
      for (final word in wrong) {
        controller.handleTapWord(word);
        if (controller.state.status != GameStatus.playing) break;
      }
      if (controller.state.status == GameStatus.playing) {
        controller.update(0.25);
      }
      safety++;
    }
    expect(controller.state.status, GameStatus.gameOver);
    expect(controller.state.lives, 0);
  });

  test('Pause, resume, and restart preserve state integrity', () {
    final controller = makeController(2);
    controller.update(2.1);
    controller.pauseGame();
    expect(controller.state.status, GameStatus.paused);
    final timeWhenPaused = controller.state.timeRemaining;
    controller.update(1.0);
    expect(controller.state.timeRemaining, timeWhenPaused);
    controller.resumeGame();
    expect(controller.state.status, GameStatus.playing);
    controller.restartGame();
    expect(controller.state.status, GameStatus.countdown);
    expect(controller.state.score, 0);
    expect(controller.state.lives, 5);
  });
}
