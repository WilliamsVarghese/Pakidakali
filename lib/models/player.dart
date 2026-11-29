import '../game_logic/board_path.dart';

/// A token keeps its progress on its owner's route, independent of orientation.
class GameToken {
  final int id;
  final int progress;
  const GameToken(this.id, [this.progress = BoardPath.reserve]);

  bool get atHome => progress == BoardPath.reserve;
  bool get finished => progress == BoardPath.finish;
}

class Player {
  final String name;
  final int seat;
  final List<GameToken> tokens;
  Player(this.name, this.seat, Iterable<GameToken> tokens)
    : tokens = List.unmodifiable(tokens);

  factory Player.start(String name, int seat) =>
      Player(name, seat, List.generate(4, (id) => GameToken(id)));

  int get finishedCount => tokens.where((token) => token.finished).length;

  Player withPositions(Map<int, int> changed) => Player(name, seat, [
    for (final token in tokens)
      GameToken(token.id, changed[token.id] ?? token.progress),
  ]);

  Map<String, dynamic> toJson() => {
    'name': name,
    'seat': seat,
    'positions': tokens.map((t) => t.progress).toList(),
  };
}
