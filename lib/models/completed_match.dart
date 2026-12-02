import 'game_state.dart';
import 'match_stats.dart';

/// The receipt also supplies the seats for a fresh rematch. It contains no board state.
class CompletedMatch {
  final List<String> names;
  final int firstSeat, winner, earned;
  final bool vsComputer;
  final Difficulty difficulty;
  final MatchStats stats;

  CompletedMatch._(
    Iterable<String> names,
    this.firstSeat,
    this.winner,
    this.vsComputer,
    this.difficulty,
    this.stats,
    this.earned,
  ) : names = List.unmodifiable(names);

  factory CompletedMatch.fromGame(GameState game, {bool legacy = false}) {
    if (!game.won) throw StateError('Match is unfinished');
    final reward = !game.vsComputer || legacy
        ? 0
        : game.current.isComputer
        ? 10
        : switch (game.difficulty) {
            Difficulty.easy => 25,
            Difficulty.medium => 50,
            Difficulty.hard => 100,
          };
    return CompletedMatch._(
      game.players.map((p) => p.name),
      game.players.first.seat,
      game.active,
      game.vsComputer,
      game.difficulty,
      game.stats,
      reward,
    );
  }

  GameState rematch() => GameState.start(
    names,
    vsComputer: vsComputer,
    difficulty: difficulty,
    humanSeat: firstSeat,
  );

  Map<String, dynamic> toJson() => {
    'names': names,
    'firstSeat': firstSeat,
    'winner': winner,
    'computer': vsComputer,
    'difficulty': difficulty.name,
    'stats': stats.toJson(),
    'earned': earned,
  };

  factory CompletedMatch.fromJson(Map data) => CompletedMatch._(
    (data['names'] as List).cast<String>(),
    data['firstSeat'] as int,
    data['winner'] as int,
    data['computer'] as bool,
    Difficulty.values.byName(data['difficulty'] as String),
    MatchStats.fromJson(data['stats'] as Map),
    data['earned'] as int,
  );
}
