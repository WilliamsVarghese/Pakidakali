import 'dart:math' as math;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:material_ui/material_ui.dart';

import '../game_logic/board_path.dart';
import '../game_logic/game_rules.dart';
import '../models/game_state.dart';
import '../utils/style.dart';
import 'ornament.dart';

const _inset = .115;
const _cell = (1 - 2 * _inset) / 5;

Offset _square(Cell c) =>
    Offset(_inset + (c.col + .5) * _cell, _inset + (c.row + .5) * _cell);
Offset _reserve(int seat, int token) {
  var p = Offset(.5 + (token - 1.5) * .091, .945);
  for (var n = 0; n < seat; n++) {
    p = Offset(1 - p.dy, p.dx);
  }
  return p;
}

class WoodenBoard extends StatelessWidget {
  final GameState game;
  final ValueChanged<int>? onToken;
  final int? selected;
  final int? movingProgress;
  final List<Capture> captured;
  const WoodenBoard({
    super.key,
    required this.game,
    this.onToken,
    this.selected,
    this.movingProgress,
    this.captured = const [],
  });

  @override
  Widget build(BuildContext context) {
    final legal = onToken == null ? <int>[] : GameRules.legalTokens(game);
    final groups = <Cell, List<(int, int)>>{};
    final targets = <Cell>{};
    for (var p = 0; p < game.players.length; p++) {
      final player = game.players[p];
      for (final t in player.tokens) {
        final step = p == game.active && t.id == selected
            ? movingProgress ?? t.progress
            : t.progress;
        if (step >= 0) {
          (groups[BoardPath.routes[player.seat][step]] ??= []).add((p, t.id));
        }
        if (p == game.active && legal.contains(t.id)) {
          targets.add(
            BoardPath.routes[player.seat][GameRules.destination(
              t,
              game.lastThrow!,
            )!],
          );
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
              final chosen = p == game.active && selected == token.id;
              final step = chosen
                  ? movingProgress ?? token.progress
                  : token.progress;
              final enabled = p == game.active && legal.contains(token.id);
              var pos = _reserve(player.seat, token.id);
              var diameter = .066;
              if (step >= 0) {
                final cell = BoardPath.routes[player.seat][step];
                final stack = groups[cell]!;
                pos = _square(cell);
                final cols = math.sqrt(stack.length).ceil();
                if (cols > 1) {
                  final order = stack.indexOf((p, token.id));
                  final rows = (stack.length / cols).ceil();
                  final gap = _cell * .88 / cols;
                  final row = order ~/ cols;
                  final rowLength = math.min(cols, stack.length - row * cols);
                  pos += Offset(
                    (order % cols - (rowLength - 1) / 2) * gap,
                    (row - (rows - 1) / 2) * gap,
                  );
                }
                diameter = cols == 1 ? _cell * .68 : _cell * .82 / cols;
              }
              final capturedNow = captured.contains((
                player: p,
                token: token.id,
              ));
              final hit =
                  math.max(diameter, step < 0 ? 0.085 : diameter) * side;
              pieces.add(
                AnimatedPositioned(
                  key: ValueKey('piece-$p-${token.id}'),
                  duration: Duration(milliseconds: capturedNow ? 450 : 110),
                  curve: Curves.easeOutCubic,
                  left: pos.dx * side - hit / 2,
                  top: pos.dy * side - hit / 2,
                  width: hit,
                  height: hit,
                  child: Semantics(
                    button: enabled,
                    label:
                        '${player.name}, token ${token.id + 1}, ${step < 0
                            ? 'in reserve'
                            : step == 24
                            ? 'finished'
                            : 'square ${step + 1}'}',
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: enabled ? () => onToken!(token.id) : null,
                      child: Center(
                        child: AnimatedScale(
                          scale: chosen ? 1.17 : 1,
                          duration: const Duration(milliseconds: 130),
                          child: CounterDisc(
                            size: diameter * side,
                            color: TableStyle.seats[player.seat],
                            number: token.id + 1,
                            highlighted: enabled || chosen,
                            flashing: capturedNow,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }
          }
          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(side * .045),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x42261309),
                  blurRadius: 18,
                  offset: Offset(0, 8),
                ),
                BoxShadow(color: Color(0xff4d301f), offset: Offset(0, 3)),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(side * .045),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Image.asset(
                      'assets/art/walnut.jpg',
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: _BoardEtching(
                          activeSeat: game.current.seat,
                          seats: game.players.map((p) => p.seat).toSet(),
                          targets: targets,
                        ),
                      ),
                    ),
                  ),
                  ...pieces,
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class CounterDisc extends StatelessWidget {
  final double size;
  final Color color;
  final int? number;
  final bool highlighted, flashing;
  const CounterDisc({
    super.key,
    required this.size,
    required this.color,
    this.number,
    this.highlighted = false,
    this.flashing = false,
  });
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        center: const Alignment(-.36, -.6),
        radius: 1.04,
        colors: [
          Color.lerp(color, Colors.white, .42)!,
          color,
          Color.lerp(color, Colors.black, .38)!,
        ],
        stops: const [0, .54, 1],
      ),
      border: Border.all(
        color: highlighted || flashing
            ? const Color(0xffffe4a2)
            : color.withValues(alpha: .8),
        width: highlighted || flashing ? 2.5 : 1,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: .5),
          offset: Offset(0, size * .07),
          blurRadius: size * .08,
        ),
        if (highlighted)
          const BoxShadow(
            color: Color(0xffe9c478),
            blurRadius: 6,
            spreadRadius: 1,
          ),
      ],
    ),
    child: Center(
      child: Container(
        width: size * .73,
        height: size * .73,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withValues(alpha: .38),
            width: .9,
          ),
        ),
        alignment: Alignment.center,
        child: number == null
            ? null
            : Text(
                '$number',
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: size * .43,
                  height: 1,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    ),
  );
}

class _BoardEtching extends CustomPainter {
  final int activeSeat;
  final Set<int> seats;
  final Set<Cell> targets;
  _BoardEtching({
    required this.activeSeat,
    required this.seats,
    required this.targets,
  });
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = .0026
      ..color = const Color(0xffe6c997);
    final frame = RRect.fromRectAndRadius(
      const Rect.fromLTWH(.009, .009, .982, .982),
      const Radius.circular(.035),
    );
    canvas.drawRRect(frame, line..color = const Color(0x99e2af79));
    canvas.drawRRect(
      frame.deflate(.009),
      line
        ..color = const Color(0x99432312)
        ..strokeWidth = .004,
    );
    final grid = Rect.fromLTRB(_inset, _inset, 1 - _inset, 1 - _inset);
    canvas.drawRect(
      grid.inflate(.008),
      line
        ..color = const Color(0xff492b1c)
        ..strokeWidth = .009,
    );
    canvas.drawRect(
      grid.inflate(.006),
      line
        ..color = const Color(0xffbd935f)
        ..strokeWidth = .002,
    );
    for (var seat = 0; seat < 4; seat++) {
      final pos = _square(BoardPath.routes[seat].first);
      canvas.drawRect(
        Rect.fromCenter(center: pos, width: _cell, height: _cell),
        Paint()
          ..color = TableStyle.seats[seat].withValues(
            alpha: seats.contains(seat) ? 0.32 : .13,
          ),
      );
      final d = Offset(_cell * .38, _cell * .38);
      line
        ..color = const Color(0xffdfbf8d)
        ..strokeWidth = .003;
      canvas.drawLine(pos - d, pos + d, line);
      canvas.drawLine(
        pos + Offset(-d.dx, d.dy),
        pos + Offset(d.dx, -d.dy),
        line,
      );
      if (seats.contains(seat)) {
        for (var t = 0; t < 4; t++) {
          final at = _reserve(seat, t);
          canvas.drawCircle(at, .035, Paint()..color = const Color(0x88351e12));
          canvas.drawCircle(
            at,
            .036,
            line
              ..color = const Color(0xaae0b17b)
              ..strokeWidth = .002,
          );
        }
      }
    }
    for (var i = 0; i <= 5; i++) {
      final at = _inset + i * _cell;
      line
        ..color = const Color(0xffe6cb9c)
        ..strokeWidth = .0035;
      canvas.drawLine(Offset(at, grid.top), Offset(at, grid.bottom), line);
      canvas.drawLine(Offset(grid.left, at), Offset(grid.right, at), line);
    }
    // Quiet direction chevrons around both circuits, clear of the pieces.
    final path = BoardPath.routes[activeSeat];
    for (var i = 0; i < 24; i++) {
      final a = _square(path[i]), b = _square(path[i + 1]);
      final dir = (b - a) / _cell;
      final side = Offset(-dir.dy, dir.dx);
      final head = a + dir * _cell * .4;
      canvas.drawPath(
        Path()
          ..moveTo(
            (head - dir * .009 + side * .009).dx,
            (head - dir * .009 + side * .009).dy,
          )
          ..lineTo(head.dx, head.dy)
          ..relativeLineTo(
            (-dir * .009 - side * .009).dx,
            (-dir * .009 - side * .009).dy,
          ),
        line
          ..color = const Color(0xaee9cfa0)
          ..strokeWidth = .0025,
      );
    }
    canvas.drawCircle(
      const Offset(.5, .5),
      _cell * .40,
      Paint()..color = const Color(0x773e2317),
    );
    canvas.drawCircle(
      const Offset(.5, .5),
      _cell * .4,
      line
        ..color = TableStyle.gold
        ..strokeWidth = .0025,
    );
    drawRosette(canvas, const Offset(.5, .5), _cell * .32, TableStyle.gold);
    for (final t in targets) {
      final center = _square(t);
      canvas.drawCircle(
        center,
        _cell * .32,
        line
          ..color = const Color(0xfffbe29d)
          ..strokeWidth = .005,
      );
    }
    for (final p in [
      const Offset(.06, .06),
      const Offset(.94, .06),
      const Offset(.94, .94),
      const Offset(.06, .94),
    ]) {
      drawRosette(canvas, p, .023, const Color(0xffcda470));
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_BoardEtching old) =>
      old.activeSeat != activeSeat ||
      !setEquals(old.targets, targets) ||
      !setEquals(old.seats, seats);
}
