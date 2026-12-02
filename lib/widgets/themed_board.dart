import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../game_logic/board_path.dart';
import '../models/board_style.dart';
import 'board_surface.dart';
import 'photo_board_geometry.dart';

/// Shared by the shop and game. Only the surface below the interactive pieces changes.
class ThemedBoard extends StatelessWidget {
  final BoardStyle style;
  const ThemedBoard(this.style, {super.key});
  @override
  Widget build(BuildContext context) {
    if (style == BoardStyle.classic) return const BoardSurface();
    return Semantics(
      image: true,
      label: '${style.title} Pakidakali board',
      child: RepaintBoundary(
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (style == BoardStyle.walnut)
              Center(
                child: FractionallySizedBox(
                  widthFactor: PhotoBoardGeometry.frame.width,
                  heightFactor: PhotoBoardGeometry.frame.height,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: Image.asset(
                      'assets/art/walnut.jpg',
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),
            CustomPaint(painter: _BoardPainter(style), isComplex: true),
          ],
        ),
      ),
    );
  }
}

class _BoardPainter extends CustomPainter {
  final BoardStyle style;
  const _BoardPainter(this.style);
  static const edge = PhotoBoardGeometry.frameInset * 1000;
  static const grid = PhotoBoardGeometry.gridInset * 1000;
  static const cell = PhotoBoardGeometry.cellSize * 1000;
  static final face = Rect.fromLTRB(edge, edge, 1000 - edge, 1000 - edge);
  static final playing = Rect.fromLTRB(grid, grid, 1000 - grid, 1000 - grid);

  Color get ink => switch (style) {
    BoardStyle.marble => const Color(0xff93692c),
    BoardStyle.kerala => const Color(0xffe1c79b),
    BoardStyle.galaxy => const Color(0xff93e0ff),
    _ => const Color(0xffe8c784),
  };
  Paint line(Color c, double width) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 1000, size.height / 1000);
    final frame = RRect.fromRectAndRadius(face, const Radius.circular(7));
    canvas.clipRRect(frame);
    final colors = switch (style) {
      BoardStyle.marble => [
        const Color(0xfffefbf2),
        const Color(0xffc7c7bd),
        const Color(0xfffaf7ef),
      ],
      BoardStyle.kerala => [
        const Color(0xff716e5a),
        const Color(0xff434d45),
        const Color(0xff6f6453),
      ],
      BoardStyle.blackGold => [
        const Color(0xff31312c),
        const Color(0xff0e1214),
        const Color(0xff292a28),
      ],
      BoardStyle.galaxy => [
        const Color(0xff101934),
        const Color(0xff261940),
        const Color(0xff081e31),
      ],
      _ => [
        const Color(0x83613927),
        const Color(0x9026120d),
        const Color(0x8056321c),
      ],
    };
    canvas.drawRect(
      face,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ).createShader(face),
    );
    final rng = math.Random(703 + style.index);
    canvas.save();
    canvas.clipRect(playing);
    switch (style) {
      case BoardStyle.marble:
        _marble(canvas, rng);
      case BoardStyle.kerala:
        _stone(canvas, rng);
      case BoardStyle.galaxy:
        _sky(canvas, rng);
      case BoardStyle.blackGold:
        _fans(canvas);
      case BoardStyle.walnut:
        _polish(canvas);
      case BoardStyle.classic:
        break;
    }
    canvas.restore();
    _border(canvas);
    for (var i = 0; i <= 5; i++) {
      final p = grid + i * cell;
      final path = Path()
        ..moveTo(grid, p)
        ..lineTo(1000 - grid, p)
        ..moveTo(p, grid)
        ..lineTo(p, 1000 - grid);
      if (style == BoardStyle.galaxy) {
        canvas.drawPath(path, line(const Color(0x606173f1), 7));
      } else {
        canvas.save();
        canvas.translate(0, 1.8);
        canvas.drawPath(path, line(const Color(0x77201b12), 3));
        canvas.restore();
      }
      canvas.drawPath(path, line(ink, 2.1));
    }
    for (final square in BoardPath.safe.where((c) => c != BoardPath.center)) {
      final at = PhotoBoardGeometry.center(square) * 1000;
      canvas.save();
      canvas.translate(at.dx, at.dy);
      final cross = Path()
        ..moveTo(-19, -19)
        ..lineTo(19, 19)
        ..moveTo(-19, 19)
        ..lineTo(19, -19);
      canvas.drawPath(cross, line(ink, 3));
      for (final angle in [0, 1, 2, 3]) {
        canvas.rotate(angle == 0 ? 0 : math.pi / 2);
        canvas.drawCircle(const Offset(0, 31), 2, Paint()..color = ink);
      }
      canvas.restore();
    }
    _seal(canvas);
    canvas.restore();
  }

  void _marble(Canvas c, math.Random r) {
    for (var k = 0; k < 22; k++) {
      var x = r.nextDouble() * 1150 - 230, y = grid - 10;
      final p = Path()..moveTo(x, y);
      final phase = r.nextDouble() * 6;
      for (var i = 0; i < 54; i++) {
        final dx = 4 + 7 * math.sin(i * .21 + phase) + r.nextDouble() * 10 - 5;
        x += dx;
        y += 15;
        p.lineTo(x, y);
        if (i % 17 == 4) {
          final branch = Path()
            ..moveTo(x, y)
            ..relativeQuadraticBezierTo(-14, 18, -9, 35)
            ..relativeQuadraticBezierTo(3, 13, -12, 32);
          c.drawPath(branch, line(const Color(0x46757b77), 1));
        }
      }
      c.drawPath(p, line(const Color(0x16a6a198), 7));
      c.drawPath(
        p,
        line(
          k % 5 == 0 ? const Color(0x908b764c) : const Color(0x59747878),
          k % 4 == 0 ? 2.2 : .95,
        ),
      );
    }
  }

  void _stone(Canvas c, math.Random r) {
    for (var i = 0; i < 2900; i++) {
      final p = Offset(
        grid + r.nextDouble() * playing.width,
        grid + r.nextDouble() * playing.height,
      );
      final size = .5 + r.nextDouble() * 1.7;
      c.drawOval(
        Rect.fromCenter(center: p, width: size * 2.8, height: size),
        Paint()
          ..color = i.isEven
              ? const Color(0x467e8874)
              : const Color(0x4936352e),
      );
    }
    for (var i = 0; i < 14; i++) {
      final x = grid + r.nextDouble() * playing.width,
          y = grid + r.nextDouble() * playing.height;
      final p = Path()
        ..moveTo(x, y)
        ..relativeLineTo(12, 9)
        ..relativeLineTo(5, 14)
        ..relativeLineTo(16, 6);
      c.drawPath(p, line(const Color(0x59605b48), 1.7));
    }
  }

  void _sky(Canvas c, math.Random r) {
    for (var i = 0; i < 17; i++) {
      final x = grid + i * 49.0, y = 640 - i * 18 + 48 * math.sin(i * .42);
      final area = Rect.fromCircle(
        center: Offset(x, y),
        radius: 125 + r.nextDouble() * 75,
      );
      c.drawOval(
        area,
        Paint()
          ..shader = RadialGradient(
            colors: [
              i.isEven ? const Color(0x345477b9) : const Color(0x43723ea9),
              const Color(0x00202b65),
            ],
          ).createShader(area),
      );
    }
    for (var i = 0; i < 350; i++) {
      final p = Offset(
        grid + r.nextDouble() * playing.width,
        grid + r.nextDouble() * playing.height,
      );
      final glow = Paint()
        ..color = i % 5 == 0
            ? const Color(0xbddfceff)
            : const Color(0x999bc6ea);
      c.drawCircle(p, .6 + r.nextDouble() * 1.2, glow);
      if (i % 31 == 0) {
        c.drawLine(p - const Offset(4, 0), p + const Offset(4, 0), glow);
        c.drawLine(p - const Offset(0, 4), p + const Offset(0, 4), glow);
      }
    }
  }

  void _fans(Canvas c) {
    for (var x = 0; x < 7; x++) {
      for (var y = 0; y < 8; y++) {
        final center = Offset(
          grid + (x + (y.isOdd ? .5 : 0)) * 140,
          grid + y * 110,
        );
        for (var j = 1; j < 8; j++) {
          final box = Rect.fromCircle(center: center, radius: j * 9.0);
          c.drawArc(
            box,
            math.pi * 1.15,
            math.pi * .7,
            false,
            line(const Color(0x327e735b), 1.15),
          );
        }
      }
    }
  }

  void _polish(Canvas c) {
    c.drawRect(
      playing,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.45, -.55),
          radius: 1.35,
          colors: [Color(0x08e9af77), Color(0x3825120e), Color(0x89311c13)],
        ).createShader(playing),
    );
  }

  void _border(Canvas c) {
    for (final inset in [2.0, 6.5, 25.5]) {
      c.drawRRect(
        RRect.fromRectAndRadius(face.deflate(inset), const Radius.circular(4)),
        line(ink.withValues(alpha: .82), inset == 2 ? 2.6 : 1.25),
      );
    }
    for (var side = 0; side < 4; side++) {
      c.save();
      c.translate(500, 500);
      c.rotate(side * math.pi / 2);
      c.translate(-500, -500);
      for (var i = 0; i < 26; i++) {
        final x = grid + i * 30.0, y = edge + 15;
        final p = Path();
        switch (style) {
          case BoardStyle.walnut:
            p.moveTo(x - 8, y + 6);
            p.quadraticBezierTo(x - 6, y - 7, x + 4, y - 6);
            p.quadraticBezierTo(x + 2, y + 3, x - 8, y + 6);
          case BoardStyle.marble:
            p.moveTo(x - 7, y);
            p.lineTo(x, y - 5);
            p.lineTo(x + 7, y);
            p.lineTo(x, y + 5);
            p.close();
          case BoardStyle.kerala:
            p.moveTo(x - 12, y + 6);
            p.quadraticBezierTo(x - 8, y - 6, x + 9, y - 7);
            p.quadraticBezierTo(x + 6, y + 5, x - 12, y + 6);
            p.lineTo(x + 4, y - 3);
          case BoardStyle.blackGold:
            p.moveTo(x - 15, y + 4);
            p.relativeLineTo(8, 0);
            p.relativeLineTo(0, -8);
            p.relativeLineTo(14, 0);
            p.relativeLineTo(0, 8);
            p.relativeLineTo(8, 0);
          case BoardStyle.galaxy:
            if (i % 3 == 0) {
              p.moveTo(x - 12, y + 4);
              p.lineTo(x - 6, y - 3);
              p.lineTo(x + 14, y - 3);
              c.drawCircle(Offset(x + 16, y - 3), 2, Paint()..color = ink);
            }
          case BoardStyle.classic:
            break;
        }
        c.drawPath(p, line(ink.withValues(alpha: .8), 1.8));
      }
      c.restore();
    }
  }

  void _seal(Canvas c) {
    c.save();
    c.translate(500, 500);
    final dark = style == BoardStyle.marble
        ? const Color(0xfff9f5e9)
        : style == BoardStyle.galaxy
        ? const Color(0xff20234b)
        : const Color(0xff352f25);
    c.drawCircle(Offset.zero, 48, Paint()..color = dark.withValues(alpha: .9));
    c.drawCircle(Offset.zero, 48, line(ink, 2.5));
    c.drawCircle(Offset.zero, 43, line(ink.withValues(alpha: .6), 1));
    if (style == BoardStyle.galaxy) {
      for (var i = 0; i < 3; i++) {
        c.rotate(math.pi / 3);
        c.drawOval(
          const Rect.fromLTRB(-33, -12, 33, 12),
          line(i.isEven ? ink : const Color(0xffcdadff), 2.2),
        );
      }
    } else if (style == BoardStyle.kerala) {
      // A standing oil lamp in low relief on the stone medallion.
      final lamp = Path()
        ..moveTo(-25, -5)
        ..quadraticBezierTo(0, 14, 25, -5)
        ..close()
        ..moveTo(-4, 3)
        ..lineTo(-3, 18)
        ..lineTo(-15, 23)
        ..lineTo(-18, 27)
        ..lineTo(18, 27)
        ..lineTo(15, 23)
        ..lineTo(3, 18)
        ..lineTo(4, 3)
        ..close()
        ..moveTo(0, -9)
        ..cubicTo(-12, -16, -1, -24, 1, -34)
        ..cubicTo(4, -25, 12, -16, 0, -9)
        ..close();
      c.drawPath(lamp, Paint()..color = ink);
      c.drawLine(const Offset(-23, -7), const Offset(23, -7), line(ink, 2));
    } else if (style == BoardStyle.marble || style == BoardStyle.blackGold) {
      // Faceted stone inlay and a stepped eight-point gold star.
      for (var i = 0; i < 8; i++) {
        final tip = i.isEven || style == BoardStyle.blackGold ? 36.0 : 23.0;
        final half = Path()
          ..moveTo(0, 0)
          ..lineTo(-6, -10)
          ..lineTo(0, -tip)
          ..close();
        c.drawPath(half, Paint()..color = ink);
        final bevel = Path()
          ..moveTo(0, 0)
          ..lineTo(6, -10)
          ..lineTo(0, -tip)
          ..close();
        c.drawPath(bevel, Paint()..color = ink.withValues(alpha: .48));
        c.rotate(math.pi / 4);
      }
    } else {
      for (var i = 0; i < 8; i++) {
        c.rotate(math.pi / 4);
        final petal = Path()
          ..moveTo(0, -5)
          ..quadraticBezierTo(-12, -19, 0, -36)
          ..quadraticBezierTo(12, -19, 0, -5)
          ..close();
        c.drawPath(
          petal,
          Paint()
            ..shader = LinearGradient(colors: [ink.withValues(alpha: .25), ink])
                .createShader(const Rect.fromLTRB(-8, -36, 8, -5)),
        );
        c.drawPath(petal, line(ink, 1.25));
      }
    }
    if (style != BoardStyle.kerala) {
      c.drawCircle(Offset.zero, 5, Paint()..color = ink);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_BoardPainter old) => old.style != style;
}
