import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

/// Local asset players. Audio is optional on devices without audio output.
class TableAudio {
  AudioPlayer? _effects;
  AudioPlayer? _music;
  Future<void> _musicQueue = Future.value();
  bool _playing = false;

  Future<void> effect(String name) async {
    try {
      final player = _effects ??= AudioPlayer();
      await player.play(AssetSource('audio/$name.wav'), volume: .65);
    } on Exception {
      // A platform audio interruption should never interrupt the turn.
    }
  }

  void music(bool enabled) {
    _musicQueue = _musicQueue.then((_) async {
      if (_playing == enabled) return;
      try {
        if (enabled) {
          final player = _music ??= AudioPlayer();
          await player.setReleaseMode(ReleaseMode.loop);
          await player.play(AssetSource('audio/table_music.wav'), volume: .32);
        } else {
          await _music?.pause();
        }
        _playing = enabled;
      } on Exception {
        _playing = false;
      }
    });
  }

  void vibrate() => unawaited(HapticFeedback.lightImpact());
}
