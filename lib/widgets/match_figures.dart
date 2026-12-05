import 'package:material_ui/material_ui.dart';

import '../models/completed_match.dart';
import '../utils/style.dart';

class MatchFigures extends StatelessWidget {
  final CompletedMatch match;
  const MatchFigures(this.match, {super.key});
  @override
  Widget build(BuildContext context) {
    final s = match.stats, elapsed = s.duration;
    final items = [
      (
        Icons.hourglass_bottom,
        'Duration',
        elapsed == null
            ? '—'
            : '${elapsed.inMinutes}m ${elapsed.inSeconds % 60}s',
      ),
      (Icons.casino_outlined, 'Throws', '${s.throws}'),
      (Icons.route_outlined, 'Moves', '${s.moves}'),
      (Icons.my_location_outlined, 'Captures', '${s.captures}'),
    ];
    return LayoutBuilder(
      builder: (context, b) {
        final cols = b.maxWidth >= 520 ? 4 : 2;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final item in items)
              Container(
                width: (b.maxWidth - (cols - 1) * 8) / cols,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 10,
                ),
                decoration: TableStyle.panel(),
                child: Row(
                  children: [
                    Icon(item.$1, color: TableStyle.gold, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.$2,
                            style: const TextStyle(
                              color: TableStyle.muted,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            item.$3,
                            style: const TextStyle(
                              fontSize: 19,
                              color: TableStyle.paper,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
