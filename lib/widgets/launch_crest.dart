import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../utils/style.dart';
import 'ornament.dart';

/// A turned walnut medallion with brass inlay, lit as the game opens.
class LaunchCrest extends StatelessWidget {
  final Animation<double> reveal;
  final double size;
  const LaunchCrest({super.key, required this.reveal, required this.size});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: reveal,
    child: Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * .045),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xffffda91),
            Color(0xff75502b),
            Color(0xffe2b777),
            Color(0xff79532f),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x7007100e),
            offset: Offset(0, 8),
            blurRadius: 18,
          ),
        ],
      ),
      child: ClipOval(
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(
              color: const Color(0xff4c301f),
              child: Image.asset(
                'assets/art/walnut.jpg',
                fit: BoxFit.cover,
                color: const Color(0x660e120b),
                colorBlendMode: BlendMode.darken,
              ),
            ),
            CustomPaint(painter: _Engraving(reveal)),
          ],
        ),
      ),
    ),
    builder: (context, child) => Transform.scale(
      scale: .93 + .07 * Curves.easeOutCubic.transform(reveal.value),
      child: child,
    ),
  );
}

class _Engraving extends CustomPainter {
  final Animation<double> reveal;
  _Engraving(this.reveal) : super(repaint: reveal);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final brass = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = TableStyle.gold;
    canvas.drawCircle(center, radius * .91, brass);
    canvas.drawCircle(
      center,
      radius * .86,
      brass..color = const Color(0xffac8956),
    );
    // A single glint travels around the rim as the crest settles.
    final t = reveal.value;
    brass.color = Color.fromRGBO(
      255,
      235,
      184,
      math.sin(math.pi * t).clamp(0, 1),
    );
    brass.strokeWidth = 2;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * .91),
      -math.pi + math.pi * 1.8 * t,
      math.pi * .65,
      false,
      brass,
    );
    drawRosette(
      canvas,
      center + const Offset(0, 1.5),
      radius * .61,
      const Color(0xff3b2111),
    );
    drawRosette(canvas, center, radius * .61, const Color(0xffffd891));
  }

  @override
  bool shouldRepaint(_Engraving old) => old.reveal != reveal;
}

/// Thin brass corner inlays like the mitred edges of the playing board.
class LaunchBorder extends CustomPainter {
  const LaunchBorder();
  @override
  void paint(Canvas canvas, Size size) {
    final edge = Paint()
      ..color = const Color(0x408ba082)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRect(Offset.zero & size, edge);
    final brass = Paint()
      ..color = const Color(0xffb99c66)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      canvas.save();
      canvas.translate(
        i == 1 || i == 2 ? size.width : 0,
        i >= 2 ? size.height : 0,
      );
      canvas.rotate(i * math.pi / 2);
      canvas.drawPath(
        Path()
          ..moveTo(0, 26)
          ..lineTo(0, 0)
          ..lineTo(26, 0)
          ..moveTo(5, 17)
          ..lineTo(5, 5)
          ..lineTo(17, 5),
        brass,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(LaunchBorder old) => false;
}
