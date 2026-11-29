import 'dart:convert';
import 'dart:math';

import 'package:chowka_bara/game_logic/board_path.dart';
import 'package:chowka_bara/game_logic/game_rules.dart';
import 'package:chowka_bara/game_logic/shell_throw.dart';
import 'package:chowka_bara/models/game_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('all 16 combinations produce the four-shell distribution', () {
    final counts = <int, int>{};
    for (var mask = 0; mask < 16; mask++) {
      counts.update(ShellThrow(mask).score, (n) => n + 1, ifAbsent: () => 1);
    }
    expect(counts, {1: 4, 2: 6, 3: 4, 4: 1, 8: 1});
  });
  test('all four paths visit 25 unique, orthogonally adjacent cells', () {
    for (final path in BoardPath.routes) {
      expect(path.length, 25);
      expect(path.toSet().length, 25);
      expect(path.last, BoardPath.center);
      for (var i = 1; i < 25; i++) {
        expect(
          (path[i].row - path[i - 1].row).abs() +
              (path[i].col - path[i - 1].col).abs(),
          1,
        );
      }
    }
  });
  final fresh = GameState.start(['Rani', 'Manu']);
  test('reserve entry consumes qualifying throw, 4 and 8 retain the turn', () {
    for (final mask in [1, 15, 0]) {
      final roll = GameRules.throwShells(fresh, ShellThrow(mask));
      expect(GameRules.legalTokens(roll), [0, 1, 2, 3]);
      final next = GameRules.move(roll, 1).state;
      expect(next.players.first.tokens[1].progress, 0);
      expect(next.active, mask == 1 ? 1 : 0);
      expect(() => GameRules.move(next, 1), throwsStateError);
    }
    for (final mask in [3, 7]) {
      final next = GameRules.throwShells(fresh, ShellThrow(mask));
      expect(next.choosing, false);
      expect(next.active, 1);
    }
  });
  GameState encounter(int step) {
    final square = BoardPath.routes[0][step];
    final enemyStep = BoardPath.routes[2].indexOf(square);
    return GameState(
      players: [
        fresh.players[0].withPositions({0: step - 1}),
        fresh.players[1].withPositions({0: enemyStep, 1: enemyStep}),
      ],
    );
  }

  test('all opponents on an unsafe landing return to reserve and grant one extra turn', () {
    final turn = GameRules.throwShells(encounter(1), ShellThrow(1));
    final result = GameRules.move(turn, 0);
    expect(result.captures.length, 2);
    expect(result.state.active, 0);
    expect(result.state.players[1].tokens.every((t) => t.atHome), true);
  });
  test('opponents share crossed safe squares without capture', () {
    final result = GameRules.move(
      GameRules.throwShells(encounter(8), ShellThrow(1)),
      0,
    );
    expect(result.captures, isEmpty);
    expect(result.state.active, 1);
    expect(result.state.players[1].tokens.first.atHome, false);
  });
  test('overshooting skips even on bonus throws, exact finish wins', () {
    final near = GameState(
      players: [
        fresh.players.first.withPositions({0: 23, 1: 24, 2: 24, 3: 24}),
        fresh.players[1],
      ],
    );
    final skip = GameRules.throwShells(near, ShellThrow(0));
    expect(skip.active, 1);
    expect(skip.choosing, false);
    final roll = GameRules.throwShells(near, ShellThrow(1));
    expect(GameRules.legalTokens(roll), [0]);
    expect(() => GameRules.throwShells(roll, ShellThrow(1)), throwsStateError);
    final won = GameRules.move(roll, 0).state;
    expect(won.won, true);
    expect(won.current.name, 'Rani');
    expect(() => GameRules.throwShells(won, ShellThrow(1)), throwsStateError);
  });
  test('a saved choice restores exactly and malformed routes are rejected', () {
    final pending = GameRules.throwShells(fresh, ShellThrow(15));
    final restored = GameState.fromJson(
      jsonDecode(jsonEncode(pending.toJson())),
    );
    expect(restored.toJson(), pending.toJson());
    expect(GameRules.legalTokens(restored), [0, 1, 2, 3]);
    final broken = jsonDecode(jsonEncode(pending.toJson()));
    broken['players'][0]['positions'][0] = 25;
    expect(() => GameState.fromJson(broken), throwsFormatException);
  });
  for (final count in [2, 3, 4]) {
    test('seeded $count-player matches terminate with a valid winner', () {
      for (var seed = 0; seed < 10; seed++) {
        final random = Random(seed);
        var game = GameState.start(
          List.generate(count, (i) => 'Player ${i + 1}'),
        );
        for (var turns = 0; turns < 15000 && !game.won; turns++) {
          game = GameRules.throwShells(game, ShellThrow.random(random));
          final moves = GameRules.legalTokens(game);
          if (moves.isNotEmpty) {
            game = GameRules.move(
              game,
              moves[random.nextInt(moves.length)],
            ).state;
          }
        }
        expect(game.won, true);
        expect(game.current.finishedCount, 4);
      }
    });
  }
}
