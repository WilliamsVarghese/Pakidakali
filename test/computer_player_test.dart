import 'dart:convert';
import 'dart:math';

import 'package:chowka_bara/game_logic/board_path.dart';
import 'package:chowka_bara/game_logic/computer_player.dart';
import 'package:chowka_bara/game_logic/game_rules.dart';
import 'package:chowka_bara/game_logic/shell_throw.dart';
import 'package:chowka_bara/models/game_state.dart';
import 'package:chowka_bara/models/match_stats.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final level in Difficulty.values) {
    for (final opponents in [1, 2, 3]) {
      test(
        '${level.label}: $opponents computer opponents use only legal moves through victory',
        () {
          var game = GameState.start(
            ['Human', for (var i = 1; i <= opponents; i++) 'Computer $i'],
            vsComputer: true,
            difficulty: level,
            humanSeat: 3,
          );
          final random = Random(100 + opponents);
          var captures = 0, moves = 0, throws = 0;
          expect(game.players.where((p) => p.isComputer).length, opponents);
          for (; throws < 12000 && !game.won; throws++) {
            game = GameRules.throwShells(game, ShellThrow.random(random));
            final legal = GameRules.legalTokens(game);
            if (legal.isEmpty) continue;
            final id = game.current.isComputer
                ? ComputerPlayer.chooseToken(game, random: random)
                : legal[random.nextInt(legal.length)];
            expect(legal, contains(id));
            final result = GameRules.move(game, id);
            captures += result.captures.length;
            moves++;
            game = result.state;
          }
          expect(game.won, isTrue);
          expect(game.stats.throws, throws);
          expect(game.stats.moves, moves);
          expect(game.stats.captures, captures);
          expect(game.stats.duration, isNotNull);
          final saved = GameState.fromJson(
            jsonDecode(jsonEncode(game.toJson())),
          );
          expect(saved.toJson(), game.toJson());
        },
      );
    }
  }

  for (final level in [Difficulty.medium, Difficulty.hard]) {
    test('${level.label} selects a strategic capture and retains the turn', () {
      final base = GameState.start(
        ['Human', 'Computer 1'],
        vsComputer: true,
        difficulty: level,
      );
      final cell = BoardPath.routes[2][1];
      final board = GameState(
        players: [
          base.players[0].withPositions({0: BoardPath.routes[0].indexOf(cell)}),
          base.players[1].withPositions({0: 0, 1: 4}),
        ],
        difficulty: level,
        active: 1,
      );
      final rolled = GameRules.throwShells(board, ShellThrow(1));
      expect(ComputerPlayer.chooseToken(rolled), 0);
      final r = GameRules.move(rolled, 0);
      expect(r.state.active, 1);
      expect(r.captures.length, 1);
      expect(r.state.players.first.tokens.first.atHome, isTrue);
    });
  }

  test('easy samples all four legal choices', () {
    final initial = GameState.start(['Human', 'CPU'], vsComputer: true);
    final rolled = GameRules.throwShells(
      GameState(
        players: initial.players,
        active: 1,
        difficulty: Difficulty.easy,
      ),
      ShellThrow(1),
    );
    final rng = Random(82);
    expect(
      {
        for (var i = 0; i < 80; i++)
          ComputerPlayer.chooseToken(rolled, random: rng),
      },
      {0, 1, 2, 3},
    );
  });

  test('computer bonus throws, skips and exact finish use the same engine', () {
    final start = GameState.start(['Human', 'CPU'], vsComputer: true);
    final near = GameState(
      players: [
        start.players.first,
        start.players.last.withPositions({0: 23, 1: 24, 2: 24, 3: 24}),
      ],
      active: 1,
    );
    expect(GameRules.throwShells(near, ShellThrow(0)).active, 0);
    final rolled = GameRules.throwShells(near, ShellThrow(1));
    expect(
      GameRules.move(rolled, ComputerPlayer.chooseToken(rolled)).state.won,
      isTrue,
    );
    for (final mask in [0, 15]) {
      final entry = GameRules.throwShells(
        GameState(players: start.players, active: 1),
        ShellThrow(mask),
      );
      expect(
        GameRules.move(entry, ComputerPlayer.chooseToken(entry)).state.active,
        1,
      );
    }
  });

  test('original v1 saves load as local and older single-opponent saves default to Medium', () {
    for (final cpu in [false, true]) {
      final json = GameState.start(['A', 'B'], vsComputer: cpu).toJson()
        ..remove('mode')
        ..remove('difficulty')
        ..remove('stats');
      final restored = GameState.fromJson(json);
      expect(restored.vsComputer, cpu);
      expect(restored.difficulty, Difficulty.medium);
      expect(restored.stats.startedAt, isNull);
    }
  });
}
