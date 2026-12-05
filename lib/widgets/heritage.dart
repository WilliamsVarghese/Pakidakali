import 'package:material_ui/material_ui.dart';

import '../utils/style.dart';
import 'counter_disc.dart';
import 'ornament.dart';

class HeritageNav extends StatelessWidget {
  final String current;
  const HeritageNav(this.current, {super.key});
  @override
  Widget build(BuildContext context) => Material(
    color: TableStyle.deep,
    child: SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: TableStyle.line)),
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Row(
              children: [
                for (final tab in const [
                  ('/home', 'Home', Icons.home_outlined),
                  ('/shop', 'Shop', Icons.storefront_outlined),
                  ('/stats', 'Statistics', Icons.bar_chart_rounded),
                  ('/profile', 'Profile', Icons.person_outline_rounded),
                ])
                  Expanded(
                    child: Semantics(
                      selected: current == tab.$1,
                      button: true,
                      child: InkWell(
                        onTap: () {
                          if (current == tab.$1) return;
                          final nav = Navigator.of(context);
                          if (tab.$1 == '/home') {
                            nav.pushNamedAndRemoveUntil('/home', (_) => false);
                          } else {
                            nav.pushNamedAndRemoveUntil(
                              tab.$1,
                              ModalRoute.withName('/home'),
                            );
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                tab.$3,
                                size: 21,
                                color: current == tab.$1
                                    ? TableStyle.gold
                                    : TableStyle.muted,
                              ),
                              Text(
                                tab.$2,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: current == tab.$1
                                      ? TableStyle.gold
                                      : TableStyle.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class BrassCorners extends CustomPainter {
  const BrassCorners();
  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 4; i++) {
      canvas.save();
      canvas.translate(i.isOdd ? size.width : 0, i >= 2 ? size.height : 0);
      canvas.scale(i.isOdd ? -1 : 1, i >= 2 ? -1 : 1);
      final line = Paint()
        ..style = PaintingStyle.stroke
        ..color = TableStyle.gold
        ..strokeWidth = 1;
      canvas.drawPath(
        Path()
          ..moveTo(4, 25)
          ..lineTo(4, 9)
          ..lineTo(9, 4)
          ..lineTo(25, 4),
        line,
      );
      canvas.drawPath(
        Path()
          ..moveTo(8, 15)
          ..lineTo(8, 8)
          ..lineTo(15, 8),
        line,
      );
      canvas.drawCircle(
        const Offset(12, 12),
        1.4,
        Paint()..color = TableStyle.gold,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(BrassCorners old) => false;
}

class SectionHeading extends StatelessWidget {
  final String label;
  const SectionHeading(this.label, {super.key});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Rosette(size: 16),
      const SizedBox(width: 8),
      Text(label, style: TableStyle.label(TableStyle.gold)),
      const SizedBox(width: 10),
      const Expanded(child: Divider(color: TableStyle.line)),
    ],
  );
}

class Medallion extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color color;
  const Medallion(
    this.icon, {
    super.key,
    this.size = 44,
    this.color = TableStyle.gold,
  });
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: TableStyle.deep,
      border: Border.all(color: color),
    ),
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: color.withValues(alpha: .35)),
      ),
      child: Icon(icon, color: color, size: size * .49),
    ),
  );
}

class ModeCards extends StatelessWidget {
  const ModeCards({super.key});
  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final cpu in [false, true]) ...[
          if (cpu) const SizedBox(width: 10),
          Expanded(
            child: Material(
              color: cpu ? const Color(0xff302d23) : TableStyle.forest,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(
                  color: cpu ? TableStyle.brass : TableStyle.forestLine,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () =>
                    Navigator.pushNamed(context, cpu ? '/computer' : '/setup'),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (cpu)
                            const Medallion(Icons.smart_toy_outlined, size: 35)
                          else
                            const SizedBox(
                              width: 56,
                              height: 35,
                              child: Stack(
                                children: [
                                  Positioned(
                                    left: 1,
                                    top: 3,
                                    child: CounterDisc(size: 31, seat: 1),
                                  ),
                                  Positioned(
                                    left: 22,
                                    top: 7,
                                    child: CounterDisc(size: 29, seat: 0),
                                  ),
                                ],
                              ),
                            ),
                          const Spacer(),
                          const Icon(
                            Icons.north_east,
                            size: 15,
                            color: TableStyle.gold,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        cpu ? 'Player vs Computer' : 'Pass & Play',
                        style: const TextStyle(
                          color: TableStyle.onForest,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        cpu ? '1–3 offline rivals' : '2–4 local players',
                        style: const TextStyle(
                          color: TableStyle.muted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}
