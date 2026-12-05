part of 'wooden_board.dart';

/// Move hints share the upright grid used by the wood surface and tap targets.
class _MoveHints extends CustomPainter {
  final Set<Cell> destinations;
  final Set<(Cell, Cell)> steps;
  const _MoveHints(this.destinations, this.steps);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width);
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = .0045
      ..color = const Color(0xffffe598);
    final arrow = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = .0033
      ..color = const Color(0xe6fff0b9);
    for (final step in steps) {
      final a = PhotoBoardGeometry.center(step.$1),
          b = PhotoBoardGeometry.center(step.$2);
      final dir = (b - a) / (b - a).distance;
      final tip = Offset.lerp(a, b, .55)!;
      final back = tip - dir * .010;
      final flank = Offset(-dir.dy, dir.dx) * .007;
      canvas.drawPath(
        Path()
          ..moveTo((back + flank).dx, (back + flank).dy)
          ..lineTo(tip.dx, tip.dy)
          ..lineTo((back - flank).dx, (back - flank).dy),
        arrow,
      );
    }
    for (final cell in destinations) {
      final contour = PhotoBoardGeometry.bounds(cell, inset: .055);
      canvas.drawRect(contour, Paint()..color = const Color(0x32fff3a9));
      canvas.drawRect(
        contour,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .009
          ..color = const Color(0xa03d301a),
      );
      canvas.drawRect(contour, edge);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MoveHints old) =>
      !setEquals(old.destinations, destinations) ||
      !setEquals(old.steps, steps);
}
