import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../utils/style.dart';
import 'ornament.dart';

/// The felt and its brass details repaint independently of the playable board.
class TableBackdrop extends StatefulWidget {
  const TableBackdrop({super.key});

  @override
  State<TableBackdrop> createState() => _TableBackdropState();
}

class _TableBackdropState extends State<TableBackdrop>
    with SingleTickerProviderStateMixin {
  late final _light = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 5),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animate =
        !MediaQuery.disableAnimationsOf(context) &&
        TickerMode.valuesOf(context).enabled &&
        (ModalRoute.isCurrentOf(context) ?? true);
    if (animate && !_light.isAnimating && !_light.isCompleted) {
      _light.forward();
    } else if (!animate) {
      _light.stop();
    }
  }

  @override
  void dispose() {
    _light.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: RepaintBoundary(child: CustomPaint(painter: _FeltLight(_light))),
  );
}

class _FeltLight extends CustomPainter {
  final Animation<double> phase;
  _FeltLight(this.phase) : super(repaint: phase);

  @override
  void paint(Canvas canvas, Size size) {
    final t = phase.value * math.pi * 2;
    final area = Offset.zero & size;
    canvas.drawRect(
      area,
      Paint()
        ..shader = RadialGradient(
          center: Alignment(-.48 + .58 * math.sin(t), -.42 + .26 * math.cos(t)),
          radius: 1.18,
          colors: const [
            Color(0xff254c39),
            TableStyle.forest,
            Color(0xff091d17),
          ],
          stops: const [0, .52, 1],
        ).createShader(area),
    );

    // Large lotus outlines skim the margins, like patterns woven into the felt.
    final radius = size.shortestSide * .29;
    for (final center in [
      Offset(size.width * 1.04, size.height * .23),
      Offset(size.width * -.04, size.height * .91),
    ]) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(.11 * math.sin(t));
      canvas.scale(1 + .04 * math.cos(t));
      drawRosette(canvas, Offset.zero, radius, const Color(0x186eaa89));
      canvas.drawCircle(
        Offset.zero,
        radius * 1.10,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = const Color(0x32779677),
      );
      canvas.restore();
    }

    final glint = Paint();
    for (var i = 0; i < 22; i++) {
      final offset = i * 2.4;
      final point = Offset(
        size.width * ((i * .618 + .03) % 1) + 9 * math.cos(t + offset),
        size.height * ((i * .383 + .12) % 1) + 13 * math.sin(t + offset),
      );
      glint.color = TableStyle.gold.withValues(
        alpha: .13 + .10 * math.sin(t + offset),
      );
      canvas.drawCircle(point, i.isEven ? 1.5 : 1, glint);
    }
  }

  @override
  bool shouldRepaint(_FeltLight old) => old.phase != phase;
}
