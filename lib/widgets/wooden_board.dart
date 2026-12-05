import 'dart:math' as math;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:material_ui/material_ui.dart';

import '../game_logic/board_path.dart';
import '../game_logic/game_rules.dart';
import '../models/game_state.dart';
import '../models/board_style.dart';
import 'themed_board.dart';
import 'counter_disc.dart';
import 'photo_board_geometry.dart';

part 'board_finish.dart';

class WoodenBoard extends StatelessWidget {
  final GameState game;
  final BoardStyle style;
  final ValueChanged<int>? onToken;
  final int? selected;
  final int? movingProgress;
  final List<Capture> captured;
  const WoodenBoard({
    super.key,
    required this.game,
    this.style = BoardStyle.classic,
    this.onToken,
    this.selected,
    this.movingProgress,
    this.captured = const [],
  });

  int _step(int player, int token) {
    if (player == game.active && token == selected && movingProgress != null) {
      return movingProgress!;
    }
    return game.players[player].tokens[token].progress;
  }

  @override
  Widget build(BuildContext context) {
    final legal = onToken == null ? <int>[] : GameRules.legalTokens(game);
    final destinations = <Cell, int>{};
    final steps = <(Cell, Cell)>{};
    final route = BoardPath.routes[game.current.seat];
    for (final id in legal) {
      final piece = game.current.tokens[id];
      final end = GameRules.destination(piece, game.lastThrow!)!;
      // Stacked or reserve pieces reaching the same cell are interchangeable.
      destinations.putIfAbsent(route[end], () => id);
      if (!piece.atHome) {
        for (var i = piece.progress; i < end; i++) {
          steps.add((route[i], route[i + 1]));
        }
      }
    }
    final groups = <Cell, List<(int, int)>>{};
    for (var p = 0; p < game.players.length; p++) {
      final player = game.players[p];
      for (final token in player.tokens) {
        final step = _step(p, token.id);
        if (step >= 0) {
          (groups[BoardPath.routes[player.seat][step]] ??= []).add((
            p,
            token.id,
          ));
        }
      }
    }

    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, box) {
          final side = box.maxWidth;
          final pieces = <Widget>[];
          for (var p = 0; p < game.players.length; p++) {
            final player = game.players[p];
            for (final token in player.tokens) {
              final id = token.id, step = _step(p, id);
              final chosen = p == game.active && id == selected;
              final enabled = p == game.active && legal.contains(id);
              var pos = PhotoBoardGeometry.reserve(player.seat, id);
              var diameter = .065;
              if (step >= 0) {
                final cell = BoardPath.routes[player.seat][step];
                final stack = groups[cell]!;
                final columns = math.sqrt(stack.length).ceil();
                final index = stack.indexOf((p, id));
                final row = index ~/ columns;
                final rows = (stack.length / columns).ceil();
                final rowLength = math.min(
                  columns,
                  stack.length - row * columns,
                );
                final spacing = .84 / columns;
                pos = PhotoBoardGeometry.point(
                  cell.col +
                      .5 +
                      (index % columns - (rowLength - 1) / 2) * spacing,
                  cell.row + .5 + (row - (rows - 1) / 2) * spacing,
                );
                diameter =
                    PhotoBoardGeometry.cellSize *
                    (columns == 1 ? .65 : .76 / columns);
              }
              final capturedNow = captured.contains((player: p, token: id));
              final hit =
                  math.max(diameter, step < 0 ? .080 : diameter * 1.12) * side;
              final location = step < 0
                  ? 'in reserve'
                  : step == BoardPath.finish
                  ? 'finished'
                  : 'square ${step + 1}';
              pieces.add(
                AnimatedPositioned(
                  key: ValueKey('piece-$p-$id'),
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : Duration(milliseconds: capturedNow ? 450 : 110),
                  curve: Curves.easeOutCubic,
                  left: pos.dx * side - hit / 2,
                  top: pos.dy * side - hit / 2,
                  width: hit,
                  height: hit,
                  child: IgnorePointer(
                    ignoring: !enabled,
                    child: Semantics(
                      button: enabled,
                      label: '${player.name}, token ${id + 1}, $location',
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: enabled ? () => onToken!(id) : null,
                        child: Center(
                          child: AnimatedScale(
                            scale: chosen ? 1.16 : 1,
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 130),
                            child: CounterDisc(
                              size: diameter * side,
                              seat: player.seat,
                              number: enabled || chosen ? id + 1 : null,
                              highlighted: enabled || chosen,
                              selected: chosen,
                              flashing: capturedNow,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }
          }
          return Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  excludeFromSemantics: true,
                  onTapUp: destinations.isEmpty
                      ? null
                      : (details) {
                          final at = details.localPosition / side;
                          for (final entry in destinations.entries) {
                            if (PhotoBoardGeometry.bounds(entry.key)
                                .contains(at)) {
                              onToken!(entry.value);
                              return;
                            }
                          }
                        },
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      FractionallySizedBox(
                        widthFactor: PhotoBoardGeometry.frame.width,
                        heightFactor: PhotoBoardGeometry.frame.height,
                        child: const DecoratedBox(
                          decoration: BoxDecoration(
                            boxShadow: [
                              BoxShadow(
                                color: Color(0x89070000),
                                offset: Offset(0, 5),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                      ),
                      ThemedBoard(style),
                      if (destinations.isNotEmpty)
                        IgnorePointer(
                          child: CustomPaint(
                            painter: _MoveHints(
                              destinations.keys.toSet(),
                              steps,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              ...pieces,
            ],
          );
        },
      ),
    );
  }
}
