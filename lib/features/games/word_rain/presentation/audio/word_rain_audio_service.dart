import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import 'word_rain_music.dart';

/// Offline audio service for WordSky Community Edition SFX and background music.
class WordRainAudioService {
  bool _sfxEnabled;
  bool _musicEnabled;
  final WordRainMusic? _music;
  final Object _musicOwner = Object();
  bool _musicRequested = false;
  bool _handoffMusic = false;
  bool hapticsEnabled = true;

  AudioPlayer? _sfxPlayer;
  Future<AudioPlayer>? _playerInit;
  bool _isDisposed = false;
  bool _sendingEffect = false;
  bool _effectsSuspended = false;
  String? _pendingEffect;

  WordRainAudioService({
    this._sfxEnabled = true,
    this._musicEnabled = true,
    this._music,
  });

  bool get musicEnabled => _musicEnabled;
  set musicEnabled(bool enabled) {
    if (enabled == _musicEnabled) return;
    _musicEnabled = enabled;
    unawaited(_syncMusic());
  }

  bool get sfxEnabled => _sfxEnabled;
  set sfxEnabled(bool enabled) {
    if (_sfxEnabled == enabled) return;
    _sfxEnabled = enabled;
    if (!enabled) _stopEffects();
  }

  void setEffectsSuspended(bool suspended) {
    if (_effectsSuspended == suspended) return;
    _effectsSuspended = suspended;
    if (suspended) _stopEffects();
  }

  void _stopEffects() {
    _pendingEffect = null;
    final player = _sfxPlayer;
    if (player != null && !_sendingEffect) {
      unawaited(player.stop().catchError((_) {}));
    }
  }

  void warmUp() {
    if (_isDisposed || _effectsSuspended || !sfxEnabled || _sfxPlayer != null) {
      return;
    }
    unawaited(_effectPlayer().then((_) {}, onError: (_) {}));
  }

  Future<AudioPlayer> _effectPlayer() {
    final existing = _sfxPlayer;
    if (existing != null) return Future.value(existing);
    return _playerInit ??= _createEffectPlayer();
  }

  Future<AudioPlayer> _createEffectPlayer() async {
    try {
      final player = AudioPlayer();
      await player.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            audioFocus: AndroidAudioFocus.none,
          ),
        ),
      );
      await player.setReleaseMode(ReleaseMode.stop);
      await player.setVolume(.875);
      if (_isDisposed) {
        unawaited(player.dispose().catchError((_) {}));
        throw StateError('Audio service disposed');
      }
      _sfxPlayer = player;
      return player;
    } catch (_) {
      _playerInit = null;
      rethrow;
    }
  }

  Future<void> _syncMusic() {
    final music = _music;
    if (music == null || _isDisposed) return Future.value();
    return _musicEnabled && _musicRequested
        ? music.play(_musicOwner)
        : music.pause(_musicOwner);
  }

  Future<void> startMusic() {
    _musicRequested = true;
    return _syncMusic();
  }

  Future<void> resumeMusic() => startMusic();

  Future<void> pauseMusic() {
    _musicRequested = false;
    return _syncMusic();
  }

  Future<void> stopMusic() {
    _musicRequested = false;
    _music?.leave(_musicOwner, keepPosition: false);
    return Future.value();
  }

  void retainMusicForNextLevel() => _handoffMusic = true;

  void playCorrectTap() {
    if (hapticsEnabled) HapticFeedback.lightImpact();
    if (sfxEnabled) _playSfx('audio/correct_tap.wav');
  }

  void playWrongTap() {
    if (hapticsEnabled) HapticFeedback.mediumImpact();
    if (sfxEnabled) _playSfx('audio/wrong_tap.wav');
  }

  void playMiss() {
    if (sfxEnabled) _playSfx('audio/miss.wav');
  }

  void playCombo() {
    if (sfxEnabled) _playSfx('audio/combo.wav');
  }

  void playStarReveal() {
    if (_effectsSuspended) return;
    if (hapticsEnabled) HapticFeedback.selectionClick();
    if (sfxEnabled) _playSfx('audio/correct_tap.wav');
  }

  void playLevelWon() {
    pauseMusic();
    if (sfxEnabled) _playSfx('audio/level_win.wav');
  }

  void playGameOver() {
    pauseMusic();
    if (sfxEnabled) _playSfx('audio/level_fail.wav');
  }

  void playButtonClick() {
    if (sfxEnabled) _playSfx('audio/button_click.wav');
  }

  void playCountdownTick() {
    if (sfxEnabled) _playSfx('audio/countdown.wav');
  }

  void playCountdownGo() {
    if (sfxEnabled) _playSfx('audio/countdown_go.wav');
  }

  void _playSfx(String assetPath) {
    if (_isDisposed || _effectsSuspended || !sfxEnabled) return;
    _pendingEffect = assetPath;
    if (!_sendingEffect) unawaited(_sendEffects());
  }

  Future<void> _sendEffects() async {
    _sendingEffect = true;
    try {
      final player = await _effectPlayer();
      while (!_isDisposed && !_effectsSuspended && sfxEnabled) {
        final asset = _pendingEffect;
        if (asset == null) break;
        _pendingEffect = null;
        try {
          await player.play(AssetSource(asset));
        } catch (_) {
          // Optional audio must never block game input.
        }
      }
      if (!_isDisposed && (_effectsSuspended || !sfxEnabled)) {
        await player.stop().catchError((_) {});
      }
    } catch (_) {
      _pendingEffect = null;
    } finally {
      _sendingEffect = false;
      if (!_isDisposed &&
          !_effectsSuspended &&
          sfxEnabled &&
          _pendingEffect != null) {
        unawaited(_sendEffects());
      }
    }
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _music?.leave(_musicOwner, keepPosition: _handoffMusic);
    _pendingEffect = null;
    try {
      _sfxPlayer?.dispose().catchError((_) {});
    } catch (_) {}
  }
}
