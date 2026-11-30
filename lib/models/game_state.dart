import '../game_logic/board_path.dart';
import '../game_logic/shell_throw.dart';
import 'player.dart';
import 'match_stats.dart';

class GameState {
  final List<Player> players;
  final int active;
  final int turn;
  final ShellThrow? lastThrow;
  final bool choosing;
  final String message;
  final Difficulty difficulty;
  final MatchStats stats;
  bool get vsComputer => players.any((player) => player.isComputer);

  GameState({
    required Iterable<Player> players,
    this.difficulty = Difficulty.medium,
    this.stats = const MatchStats(),
    this.active = 0,
    this.turn = 1,
    this.lastThrow,
    this.choosing = false,
    this.message = 'Throw the shells to begin.',
  }) : players = List.unmodifiable(players);

  factory GameState.start(
    List<String> names, {
    bool vsComputer = false,
    Difficulty difficulty = Difficulty.medium,
    int humanSeat = 0,
  }) {
    RangeError.checkValueInInterval(humanSeat, 0, 3, 'humanSeat');
    final seats = BoardPath.seats(names.length);
    return GameState(
      difficulty: difficulty,
      stats: MatchStats.start(),
      players: [
        for (var i = 0; i < names.length; i++)
          Player.start(
            names[i].trim().isEmpty ? 'Player ${i + 1}' : names[i].trim(),
            (seats[i] + (vsComputer ? humanSeat : 0)) % 4,
            isComputer: vsComputer && i > 0,
          ),
      ],
    );
  }

  Player get current => players[active];
  bool get won => current.finishedCount == 4;

  Map<String, dynamic> toJson() => {
    'version': 1,
    'mode': vsComputer ? 'computer' : 'local',
    'difficulty': difficulty.name,
    'stats': stats.toJson(),
    'players': players.map((p) => p.toJson()).toList(),
    'active': active,
    'turn': turn,
    'mask': lastThrow?.mask,
    'choosing': choosing,
    'message': message,
  };

  /// Validate the stored board and statistics before displaying a result.
  factory GameState.fromJson(Map<String, dynamic> data) {
    if (data['version'] != 1) {
      throw const FormatException('Unknown save version');
    }
    final raw = data['players'] as List;
    final seats = BoardPath.seats(raw.length);
    final players = <Player>[];
    final vsComputer = raw.any((p) => (p as Map)['computer'] == true);
    final origin = vsComputer ? (raw.first as Map)['seat'] as int : 0;
    if (origin < 0 ||
        origin > 3 ||
        (data['mode'] != null &&
            data['mode'] != (vsComputer ? 'computer' : 'local'))) {
      throw const FormatException('Invalid match seats or mode');
    }
    for (var i = 0; i < raw.length; i++) {
      final p = raw[i] as Map;
      final name = (p['name'] as String).trim();
      final pos = (p['positions'] as List).cast<int>();
      final computer = p['computer'] as bool? ?? false;
      if (computer != (vsComputer && i > 0) ||
          p['seat'] != (seats[i] + origin) % 4 ||
          name.isEmpty ||
          pos.length != 4 ||
          pos.any((n) => n < -1 || n > BoardPath.finish)) {
        throw const FormatException('Invalid player');
      }
      players.add(
        Player(
          name,
          p['seat'] as int,
          List.generate(4, (j) => GameToken(j, pos[j])),
          isComputer: computer,
        ),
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
      difficulty: Difficulty.values.byName(
        data['difficulty'] as String? ?? 'medium',
      ),
      stats: data['stats'] == null
          ? const MatchStats()
          : MatchStats.fromJson(data['stats'] as Map),
      active: active,
      turn: turn,
      lastThrow: mask == null ? null : ShellThrow(mask),
      choosing: choosing,
      message: data['message'] as String,
    );
  }
}
