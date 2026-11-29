import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../game_logic/game_rules.dart';
import '../models/game_state.dart';
import 'table_audio.dart';

class TableStore extends ChangeNotifier {
  final audio = TableAudio();
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  GameState? game;
  String profileName = '';
  bool sound = true, music = false, vibration = true;
  bool saveFailed = false;
  bool _foreground = true;
  Future<void> _writes = Future.value();

  Future<void> load() async {
    try {
      profileName = await _prefs.getString('profile.name') ?? '';
      final settings = await _prefs.getString('settings.v1');
      if (settings != null) {
        final values = jsonDecode(settings) as Map;
        sound = values['sound'] == true;
        music = values['music'] == true;
        vibration = values['vibration'] == true;
      }
      final raw = await _prefs.getString('match.v1');
      if (raw != null) {
        final restored = GameState.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
        if (!restored.choosing || GameRules.legalTokens(restored).isNotEmpty) {
          game = restored;
        }
      }
    } on FormatException {
      game = null;
    } on TypeError {
      game = null;
    } on RangeError {
      game = null;
    } on ArgumentError {
      game = null;
    } on Exception {
      saveFailed = true;
    }
    notifyListeners();
  }

  bool get canContinue => game != null && !game!.won;

  // Queue writes in turn order, so an older snapshot cannot overwrite a newer move.
  Future<void> _persist(String key, String value) {
    _writes = _writes.then((_) async {
      try {
        await _prefs.setString(key, value);
        if (saveFailed) {
          saveFailed = false;
          notifyListeners();
        }
      } on Exception {
        saveFailed = true;
        notifyListeners();
      }
    });
    return _writes;
  }

  Future<void> saveProfile(String name) {
    profileName = name.trim();
    notifyListeners();
    return _persist('profile.name', profileName);
  }

  Future<void> save(GameState next) {
    game = next;
    notifyListeners();
    return _persist('match.v1', jsonEncode(next.toJson()));
  }

  Future<void> restart() =>
      save(GameState.start([for (final p in game!.players) p.name]));

  void settings({bool? newSound, bool? newMusic, bool? newVibration}) {
    sound = newSound ?? sound;
    music = newMusic ?? music;
    vibration = newVibration ?? vibration;
    if (newMusic != null) audio.music(music && _foreground);
    notifyListeners();
    _persist(
      'settings.v1',
      jsonEncode({'sound': sound, 'music': music, 'vibration': vibration}),
    );
  }

  void foreground(bool value) {
    _foreground = value;
    audio.music(music && value);
  }

  void feedback(String cue, {bool tactile = true}) {
    if (sound && _foreground) audio.effect(cue);
    if (vibration && tactile && _foreground) audio.vibrate();
  }
}
