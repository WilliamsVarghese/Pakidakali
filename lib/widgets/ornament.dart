import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../utils/style.dart';

/// Eight carved petals, used for the game mark and the center square.
void drawRosette(Canvas canvas, Offset center, double radius, Color color) {
  canvas.save();
  canvas.translate(center.dx, center.dy);
  final paint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = radius * .075
    ..strokeJoin = StrokeJoin.round
    ..color = color;
  for (var i = 0; i < 8; i++) {
    final petal = Path()
      ..moveTo(0, -radius * .23)
      ..quadraticBezierTo(-radius * .32, -radius * .54, 0, -radius)
      ..quadraticBezierTo(radius * .32, -radius * .54, 0, -radius * .23)
      ..close();
    canvas.drawPath(petal, paint);
    canvas.rotate(math.pi / 4);
  }
  canvas.drawCircle(Offset.zero, radius * .12, Paint()..color = color);
  canvas.restore();
}

class Rosette extends StatelessWidget {
  final double size;
  final Color color;
  const Rosette({super.key, this.size = 34, this.color = TableStyle.gold});
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _Flower(color));
}

class _Flower extends CustomPainter {
  final Color color;
  const _Flower(this.color);
  @override
  void paint(Canvas canvas, Size size) => drawRosette(
    canvas,
    size.center(Offset.zero),
    size.shortestSide * .48,
    color,
  );
  @override
  bool shouldRepaint(_Flower old) => old.color != color;
}

class Brand extends StatelessWidget {
  const Brand({super.key});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 40,
        height: 40,
        decoration: const BoxDecoration(
          color: TableStyle.forest,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: const Rosette(size: 29),
      ),
      const SizedBox(width: 11),
      Text('Chowka Bara', style: TableStyle.title(25)),
    ],
  );
}
