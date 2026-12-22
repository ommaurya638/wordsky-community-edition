import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final wordRainMusicProvider = Provider<WordRainMusic>((ref) {
  final music = WordRainMusic();
  ref.onDispose(music.dispose);
  return music;
});

/// One local soundtrack for the campaign, shared across level route changes.
class WordRainMusic {
  static const asset = 'audio/sky_garden.ogg';
  static const alternateAsset = 'audio/sky_garden.m4a';
  static const volume = .18;
  static const _fadeStep = Duration(milliseconds: 24);
  static const _handoffWindow = Duration(seconds: 8);

  final AudioPlayer Function() _createPlayer;
  AudioPlayer? _player;
  Object? _owner;
  Timer? _handoff;
  bool _ready = false;
  bool _playing = false;
  bool _wanted = false;
  bool _disposed = false;
  int _revision = 0;
  Future<void> _work = Future.value();

  WordRainMusic({AudioPlayer Function()? createPlayer})
    : _createPlayer = createPlayer ?? AudioPlayer.new;

  Future<void> play(Object owner) {
    if (_disposed) return _work;
    _handoff?.cancel();
    if (identical(_owner, owner) && _wanted) return _work;
    _owner = owner;
    _wanted = true;
    return _apply();
  }

  Future<void> pause(Object owner) {
    if (!identical(_owner, owner) || !_wanted) return _work;
    _wanted = false;
    return _apply();
  }

  void leave(Object owner, {required bool keepPosition}) {
    if (!identical(_owner, owner)) return;
    _owner = null;
    _wanted = false;
    if (keepPosition) {
      unawaited(_apply());
      _handoff = Timer(_handoffWindow, () => unawaited(_apply()));
    } else {
      unawaited(_apply());
    }
  }

  Future<void> _apply() {
    final revision = ++_revision;
    _work = _work.then((_) async {
      if (revision != _revision) return;
      try {
        if (_disposed || (_owner == null && _handoff?.isActive != true)) {
          await _dropPlayer();
          return;
        }
        if (!_wanted) {
          if (_playing) {
            await _player!.pause();
            _playing = false;
          }
          return;
        }
        if (_playing) {
          await _player!.setVolume(volume);
          return;
        }
        final player = _player ??= _createPlayer();
        if (!_ready) {
          await player.setAudioContext(
            AudioContext(
              android: const AudioContextAndroid(
                usageType: AndroidUsageType.game,
                audioFocus: AndroidAudioFocus.gain,
              ),
            ),
          );
          await player.setReleaseMode(ReleaseMode.loop);
          await player.setSource(
            AssetSource(
              !kIsWeb && defaultTargetPlatform == TargetPlatform.android
                  ? asset
                  : alternateAsset,
            ),
          );
          _ready = true;
        }
        if (revision != _revision) return;
        await player.setVolume(0);
        if (revision != _revision) return;
        await player.resume();
        _playing = true;
        for (var step = 1; step <= 7; step++) {
          await Future<void>.delayed(_fadeStep);
          if (revision != _revision) return;
          await player.setVolume(volume * step / 7);
        }
      } catch (_) {
        // Optional audio must not interrupt or block a level.
        await _dropPlayer();
        if (revision == _revision) _wanted = false;
      }
    });
    return _work;
  }

  Future<void> _dropPlayer() async {
    final player = _player;
    _player = null;
    _playing = false;
    _ready = false;
    try {
      await player?.dispose();
    } catch (_) {
      // Platform audio disposal is best effort.
    }
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _handoff?.cancel();
    unawaited(_apply());
  }
}
