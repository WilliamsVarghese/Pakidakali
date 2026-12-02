import 'dart:convert';

import '../models/completed_match.dart';
import 'economy_store.dart';

import '../models/game_state.dart';
import 'table_audio.dart';

class TableStore extends EconomyStore {
  final audio = TableAudio();
  GameState? game;
  bool _completing = false;
  String profileName = '';
  bool sound = true, music = false, vibration = true;
  bool saveFailed = false;
  bool _foreground = true;
  Future<void> _writes = Future.value();

  Future<void> load() async {
    try {
      profileName = await preferences.getString('profile.name') ?? '';
      final settings = await preferences.getString('settings.v1');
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
    await loadEconomy();
  }

  Future<void> _persist(String key, String value) {
    _writes = _writes.then((_) async {
      try {
        await preferences.setString(key, value);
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

  Future<bool> completeGame(GameState result) async {
    if (!result.won || !identical(game, result) || _completing) return false;
    _completing = true;
    try {
      final outcome = await recordVictory(CompletedMatch.fromGame(result));
      if (outcome != ShopOutcome.success) return false;
      if (identical(game, result)) discardGame();
      return true;
    } finally {
      _completing = false;
    }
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
    if (value && !_foreground) refreshEconomy();
    _foreground = value;
    audio.music(music && value);
  }

  void feedback(String cue, {bool tactile = true}) {
    if (sound && _foreground) audio.effect(cue);
    if (vibration && tactile && _foreground) audio.vibrate();
  }
}
