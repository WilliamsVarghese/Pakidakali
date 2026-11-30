import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/game_state.dart';
import 'table_audio.dart';

class TableStore extends ChangeNotifier {
  final audio = TableAudio();
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  GameState? game;
  GameState? lastResult;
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
    } on Exception {
      saveFailed = true;
    } on TypeError {
      saveFailed = true;
    }
    try {
      final result = await _prefs.getString('result.v1');
      lastResult = _completedResult(result);
      final legacy = await _prefs.getString('match.v1');
      if (legacy != null) {
        final finished = _completedResult(legacy);
        if (lastResult == null && finished != null) {
          await _prefs.setString('result.v1', legacy);
          lastResult = finished;
        }
        await _prefs.remove('match.v1');
      }
    } on Exception {
      saveFailed = true;
    }
    notifyListeners();
  }

  // Older versions used one key for both a live board and a final result.
  GameState? _completedResult(String? raw) {
    if (raw == null) return null;
    try {
      final match = GameState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      return match.won ? match : null;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    } on ArgumentError {
      return null;
    }
  }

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

  void updateGame(GameState next) {
    game = next;
    notifyListeners();
  }

  void discardGame() {
    game = null;
    notifyListeners();
  }

  void completeGame(GameState result) {
    if (!result.won) throw StateError('The match is unfinished');
    lastResult = result;
    discardGame();
    _persist('result.v1', jsonEncode(result.toJson()));
  }

  void restart(GameState previous) => updateGame(
    GameState.start(
      [for (final p in previous.players) p.name],
      vsComputer: previous.vsComputer,
      difficulty: previous.difficulty,
      humanSeat: previous.players.first.seat,
    ),
  );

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
