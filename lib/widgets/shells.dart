import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../game_logic/shell_throw.dart';

/// Each shell has a distinct mouth-up and rounded-back painting.
class Cowries extends StatelessWidget {
  final ShellThrow? roll;
  final double motion;
  const Cowries({super.key, this.roll, this.motion = 0});
  @override
  Widget build(BuildContext context) => Semantics(
    label: roll == null ? 'Four cowrie shells' : 'Shell score ${roll!.score}',
    child: SizedBox(
      width: 170,
      height: 60,
      child: CustomPaint(painter: _ShellPainter(roll, motion)),
    ),
  );
}

class _ShellPainter extends CustomPainter {
  final ShellThrow? roll;
  final double motion;
  _ShellPainter(this.roll, this.motion);
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 144, size.height / 52);
    for (var i = 0; i < 4; i++) {
      final phase = motion * math.pi * 2;
      final lift = math.sin(motion * math.pi);
      canvas.save();
      canvas.translate(
        19.0 + 35 * i,
        27 + (i.isEven ? 2 : -2) - lift * (6 + 3 * math.sin(phase + i)),
      );
      canvas.rotate([-.55, .34, -.22, .61][i] + phase * (i.isEven ? 1 : -1));
      final up = lift > .3
          ? (motion * 10 + i).floor().isEven
          : roll?.mouthUp(i) ?? i.isEven;
      final shape = Path()
        ..moveTo(0, -18)
        ..cubicTo(12, -17, 15, 5, 7, 15)
        ..cubicTo(2, 23, -10, 17, -11, 6)
        ..cubicTo(-14, -5, -9, -17, 0, -18)
        ..close();
      canvas.drawShadow(shape, Colors.black, 2.5, true);
      final rect = const Rect.fromLTWH(-14, -20, 28, 40);
      canvas.drawPath(
        shape,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xfffffcdf), Color(0xffedd9ae), Color(0xffa47a52)],
          ).createShader(rect),
      );
      if (up) {
        canvas.drawPath(
          Path()
            ..moveTo(0, -13)
            ..cubicTo(-6, -6, 5, 5, 0, 14)
            ..cubicTo(8, 4, -1, -6, 0, -13),
          Paint()..color = const Color(0xff61432e),
        );
        for (var n = -5; n <= 5; n++) {
          final yy = n * 2.2;
          canvas.drawLine(
            Offset(-3, yy),
            Offset(1.1, yy + 1.3),
            Paint()
              ..color = const Color(0xffbda47b)
              ..strokeWidth = 1,
          );
        }
      } else {
        canvas.drawPath(
          Path()
            ..moveTo(-4, -12)
            ..quadraticBezierTo(-9, -3, -6, 5),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2
            ..strokeCap = StrokeCap.round
            ..color = const Color(0xcffffff0),
        );
      }
      canvas.restore();
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShellPainter old) =>
      old.roll?.mask != roll?.mask || old.motion != motion;
}
