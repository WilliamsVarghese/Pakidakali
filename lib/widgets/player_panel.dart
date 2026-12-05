import 'package:material_ui/material_ui.dart';

import '../models/game_state.dart';
import '../models/player.dart';
import '../utils/style.dart';
import 'counter_disc.dart';

class PlayerPanel extends StatelessWidget {
  final Player player;
  final bool active;
  const PlayerPanel(this.player, {super.key, required this.active});
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: TableStyle.motion(context, 180),
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(
      color: active ? TableStyle.forest : TableStyle.deep,
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: active ? TableStyle.gold : TableStyle.line),
      boxShadow: active
          ? const [BoxShadow(color: Color(0x338e753a), blurRadius: 8)]
          : null,
    ),
    child: Row(
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            CounterDisc(size: 34, seat: player.seat),
            Positioned(
              right: -2,
              bottom: 0,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: TableStyle.deep,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  player.isComputer
                      ? Icons.smart_toy_outlined
                      : Icons.person_outline,
                  size: 14,
                  color: TableStyle.paper,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                player.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: TableStyle.paper,
                ),
              ),
              Wrap(
                spacing: 6,
                children: [
                  if (active)
                    Text(
                      player.isComputer ? 'Computer turn' : 'Your turn',
                      style: const TextStyle(
                        fontSize: 12,
                        color: TableStyle.gold,
                      ),
                    ),
                  Text(
                    '${player.finishedCount}/4 finished',
                    style: const TextStyle(
                      fontSize: 12,
                      color: TableStyle.muted,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class TableSeats extends StatelessWidget {
  final GameState game;
  final List<int> indices;
  const TableSeats(this.game, this.indices, {super.key});
  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (final i in indices) ...[
        if (i != indices.first) const SizedBox(width: 6),
        Expanded(child: PlayerPanel(game.players[i], active: game.active == i)),
      ],
    ],
  );
}
