import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../models/game_state.dart';
import '../services/table_store.dart';
import '../utils/style.dart';
import '../widgets/chrome.dart';
import '../widgets/ornament.dart';
import '../widgets/counter_disc.dart';

class WinnerScreen extends StatelessWidget {
  final TableStore store;
  final GameState match;
  const WinnerScreen(this.store, {super.key, required this.match});
  @override
  Widget build(BuildContext context) {
    final player = match.current;
    final stats = match.stats;
    final duration = stats.duration;
    final elapsed = duration == null
        ? 'Unavailable'
        : '${duration.inMinutes}m ${duration.inSeconds.remainder(60)}s';
    return PageShell(
      title: 'Game complete',
      back: () => openHome(context),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 35),
        decoration: BoxDecoration(
          color: TableStyle.deep,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1650),
              builder: (context, t, _) => CustomPaint(
                painter: _Petals(t),
                child: SizedBox(
                  width: 220,
                  height: 150,
                  child: Center(
                    child: Transform.scale(
                      scale: .65 + .35 * Curves.easeOutBack.transform(t),
                      child: const Rosette(size: 78),
                    ),
                  ),
                ),
              ),
            ),
            Text('WINNER', style: TableStyle.label(TableStyle.gold)),
            const SizedBox(height: 6),
            Text(
              player.name,
              textAlign: TextAlign.center,
              style: TableStyle.title(48, TableStyle.paper),
            ),
            const SizedBox(height: 12),
            Text(
              player.isComputer
                  ? 'Computer victory. Try a rematch to challenge the table again.'
                  : match.vsComputer
                  ? 'Human victory! You brought all four tokens to the lotus.'
                  : 'Human victory! All four tokens reached the lotus.',
              textAlign: TextAlign.center,
              style: TextStyle(color: TableStyle.paper, fontSize: 16),
            ),
            const SizedBox(height: 19),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 1; i <= 4; i++)
                  Padding(
                    padding: const EdgeInsets.all(4),
                    child: CounterDisc(size: 34, seat: player.seat, number: i),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 20,
              runSpacing: 12,
              children: [
                for (final stat in [
                  (
                    'Mode',
                    match.vsComputer ? 'Player vs Computer' : 'Pass & Play',
                  ),
                  if (match.vsComputer) ('Difficulty', match.difficulty.label),
                  ('Match duration', elapsed),
                  ('Throws', '${stats.throws}'),
                  ('Moves', '${stats.moves}'),
                  ('Captures', '${stats.captures}'),
                ])
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(stat.$1, style: TableStyle.label(TableStyle.gold)),
                      Text(
                        stat.$2,
                        style: const TextStyle(
                          color: TableStyle.paper,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
            if (stats.startedAt == null)
              const Padding(
                padding: EdgeInsets.only(top: 12),
                child: Text(
                  'Earlier match statistics were not recorded in this save.',
                  style: TextStyle(color: TableStyle.mutedOnForest),
                ),
              ),
            const SizedBox(height: 24),
            TableButton('Play again', Icons.replay_rounded, () {
              store.restart(match);
              openGame(context);
            }, gold: true),
            TextButton(
              onPressed: () => openHome(context),
              child: const Text(
                'Return to home',
                style: TextStyle(color: TableStyle.paper),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Petals extends CustomPainter {
  final double t;
  const _Petals(this.t);
  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    for (var i = 0; i < 30; i++) {
      final a = i * 2.39996;
      final r = (18 + 75 * Curves.easeOut.transform(t)) * (.65 + (i % 4) * .13);
      canvas.save();
      canvas.translate(
        center.dx + math.cos(a) * r,
        center.dy + math.sin(a) * r * .8,
      );
      canvas.rotate(a + t * 2);
      canvas.drawOval(
        const Rect.fromLTWH(-1.5, -3, 3, 6),
        Paint()
          ..color = TableStyle.gold.withValues(
            alpha: math.sin(t * math.pi).clamp(0, 1),
          ),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Petals old) => old.t != t;
}
