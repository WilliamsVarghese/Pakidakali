import '../models/game_state.dart';
import '../models/player.dart';
import 'board_path.dart';
import 'shell_throw.dart';

typedef Capture = ({int player, int token});

class MoveResult {
  final GameState state;
  final List<Capture> captures;
  final int destination;
  const MoveResult(this.state, this.captures, this.destination);
}

/// Pure turn transitions. Screens animate the returned result and never decide legality.
abstract final class GameRules {
  static int? destination(GameToken token, ShellThrow roll) {
    if (token.finished) return null;
    if (token.atHome) return roll.allowsEntry ? 0 : null;
    final next = token.progress + roll.score;
    return next <= BoardPath.finish ? next : null;
  }

  static List<int> legalTokens(GameState game) {
    if (!game.choosing || game.won) return [];
    return [
      for (final t in game.current.tokens)
        if (destination(t, game.lastThrow!) != null) t.id,
    ];
  }

  static GameState throwShells(GameState game, ShellThrow roll) {
    if (game.choosing || game.won) throw StateError('Cannot throw now');
    final choose = game.current.tokens.any((t) => destination(t, roll) != null);
    return GameState(
      difficulty: game.difficulty,
      stats: game.stats.thrown(),
      players: game.players,
      active: choose ? game.active : (game.active + 1) % game.players.length,
      turn: choose ? game.turn : game.turn + 1,
      choosing: choose,
      lastThrow: roll,
      message: choose
          ? 'Choose a highlighted token to move.'
          : '${game.current.name} threw ${roll.score}. No legal move. Turn passed.',
    );
  }

  static MoveResult move(GameState game, int id) {
    if (!legalTokens(game).contains(id)) throw StateError('Illegal token move');
    final roll = game.lastThrow!;
    final owner = game.current;
    final target = destination(owner.tokens[id], roll)!;
    final square = BoardPath.routes[owner.seat][target];
    final captures = <Capture>[];
    final players = [...game.players];
    players[game.active] = owner.withPositions({id: target});
    if (!BoardPath.safe.contains(square)) {
      for (var i = 0; i < players.length; i++) {
        if (i == game.active) continue;
        final enemy = players[i];
        final resets = <int, int>{};
        for (final t in enemy.tokens) {
          if (!t.atHome && BoardPath.routes[enemy.seat][t.progress] == square) {
            captures.add((player: i, token: t.id));
            resets[t.id] = BoardPath.reserve;
          }
        }
        if (resets.isNotEmpty) players[i] = enemy.withPositions(resets);
      }
    }
    final won = players[game.active].finishedCount == 4;
    final bonus = captures.isNotEmpty || roll.bonus;
    final action = captures.isNotEmpty
        ? 'captured ${captures.length == 1 ? 'a token' : '${captures.length} tokens'}'
        : target == 0
        ? 'entered the board'
        : target == BoardPath.finish
        ? 'reached the lotus'
        : 'moved ${roll.score}';
    return MoveResult(
      GameState(
        difficulty: game.difficulty,
        stats: game.stats.moved(captures.length, won),
        players: players,
        active: won || bonus ? game.active : (game.active + 1) % players.length,
        turn: game.turn + 1,
        lastThrow: roll,
        message: won
            ? '${owner.name} brought all four tokens home.'
            : '${owner.name} $action.${bonus ? ' Throw again.' : ''}',
      ),
      captures,
      target,
    );
  }
}
