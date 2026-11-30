import 'dart:math';

import '../models/game_state.dart';
import '../models/match_stats.dart';
import 'board_path.dart';
import 'game_rules.dart';
import 'shell_throw.dart';

/// Scores hypothetical legal moves. The actual throw is made by the table.
abstract final class ComputerPlayer {
  // Group the 16 equally likely shell orientations by score. Use the engine's
  // own ShellThrow instances for both probability and hypothetical movement.
  static final _outcomes = _shellOutcomes();
  static List<({ShellThrow roll, double probability})> _shellOutcomes() {
    final groups = <int, List<ShellThrow>>{};
    for (var mask = 0; mask < 16; mask++) {
      final roll = ShellThrow(mask);
      (groups[roll.score] ??= []).add(roll);
    }
    return [
      for (final group in groups.values)
        (roll: group.first, probability: group.length / 16),
    ];
  }

  static int chooseToken(GameState game, {Random? random}) {
    final legal = GameRules.legalTokens(game);
    if (legal.isEmpty) throw StateError('No legal computer move');
    if (game.difficulty == Difficulty.easy) {
      return legal[(random ?? Random()).nextInt(legal.length)];
    }
    var best = legal.first;
    double high = double.negativeInfinity;
    for (final id in legal) {
      final move = GameRules.move(game, id);
      final target = move.destination;
      final square = BoardPath.routes[game.current.seat][target];
      final safe = BoardPath.safe.contains(square);
      final risk = safe ? 0.0 : _exposure(move.state, game.active, square);
      final token = game.current.tokens[id];
      var score =
          target * .55 +
          (safe ? 9 : 0) +
          (token.atHome ? 6 : 0) +
          (target == BoardPath.finish ? 160 : 0) +
          move.captures.length * 55 -
          risk * (18 + target);
      if (game.difficulty == Difficulty.hard) {
        for (final capture in move.captures) {
          score += game.players[capture.player].tokens[capture.token].progress;
        }
        if (!move.state.won) score += _nextThrowValue(move.state, game.active);
      }
      if (score > high) {
        best = id;
        high = score;
      }
    }
    return best;
  }

  // Chance that at least one opponent could land on this square given one
  // throw each. This is a risk estimate, since intervening moves can change it.
  static double _exposure(GameState game, int owner, Cell square) {
    var survival = 1.0;
    for (var i = 0; i < game.players.length; i++) {
      if (i == owner) continue;
      final enemy = game.players[i];
      final target = BoardPath.routes[enemy.seat].indexOf(square);
      var chance = 0.0;
      for (final outcome in _outcomes) {
        if (enemy.tokens.any(
          (t) => GameRules.destination(t, outcome.roll) == target,
        )) {
          chance += outcome.probability;
        }
      }
      survival *= 1 - chance;
    }
    return 1 - survival;
  }

  // One-ply expectimax: model the next seat's best reply for each score,
  // including our own follow-up when a capture or a bonus keeps the turn.
  static double _nextThrowValue(GameState next, int owner) {
    var expectation = 0.0;
    for (final outcome in _outcomes) {
      final rolled = GameRules.throwShells(next, outcome.roll);
      var bestReply = 0.0;
      for (final id in GameRules.legalTokens(rolled)) {
        final reply = GameRules.move(rolled, id);
        final relevant = reply.captures
            .where((c) => next.active == owner || c.player == owner)
            .length;
        final value =
            (reply.state.won ? 220.0 : 0.0) +
            (reply.destination == BoardPath.finish ? 70 : 0) +
            relevant * 42 +
            reply.destination * .28;
        bestReply = max(bestReply, value);
      }
      expectation += outcome.probability * bestReply;
    }
    return expectation * (next.active == owner ? .6 : -.6);
  }
}
