import '../game_logic/board_path.dart';
import '../game_logic/shell_throw.dart';
import 'player.dart';

class GameState {
  final List<Player> players;
  final int active;
  final int turn;
  final ShellThrow? lastThrow;
  final bool choosing;
  final String message;

  GameState({
    required Iterable<Player> players,
    this.active = 0,
    this.turn = 1,
    this.lastThrow,
    this.choosing = false,
    this.message = 'Throw the shells to begin.',
  }) : players = List.unmodifiable(players);

  factory GameState.start(List<String> names) {
    final seats = BoardPath.seats(names.length);
    return GameState(
      players: [
        for (var i = 0; i < names.length; i++)
          Player.start(
            names[i].trim().isEmpty ? 'Player ${i + 1}' : names[i].trim(),
            seats[i],
          ),
      ],
    );
  }

  Player get current => players[active];
  bool get won => current.finishedCount == 4;

  Map<String, dynamic> toJson() => {
    'version': 1,
    'players': players.map((p) => p.toJson()).toList(),
    'active': active,
    'turn': turn,
    'mask': lastThrow?.mask,
    'choosing': choosing,
    'message': message,
  };

  /// Validate the whole snapshot before offering Continue Game.
  factory GameState.fromJson(Map<String, dynamic> data) {
    if (data['version'] != 1) {
      throw const FormatException('Unknown save version');
    }
    final raw = data['players'] as List;
    final seats = BoardPath.seats(raw.length);
    final players = <Player>[];
    for (var i = 0; i < raw.length; i++) {
      final p = raw[i] as Map;
      final name = (p['name'] as String).trim();
      final pos = (p['positions'] as List).cast<int>();
      if (p['seat'] != seats[i] ||
          name.isEmpty ||
          pos.length != 4 ||
          pos.any((n) => n < -1 || n > BoardPath.finish)) {
        throw const FormatException('Invalid player');
      }
      players.add(
        Player(name, seats[i], List.generate(4, (j) => GameToken(j, pos[j]))),
      );
    }
    final active = data['active'] as int;
    final turn = data['turn'] as int;
    final mask = data['mask'] as int?;
    final choosing = data['choosing'] as bool;
    if (active < 0 ||
        active >= players.length ||
        turn < 1 ||
        (choosing && mask == null)) {
      throw const FormatException('Invalid turn');
    }
    return GameState(
      players: players,
      active: active,
      turn: turn,
      lastThrow: mask == null ? null : ShellThrow(mask),
      choosing: choosing,
      message: data['message'] as String,
    );
  }
}
