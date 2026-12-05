import 'package:material_ui/material_ui.dart';

import '../services/table_store.dart';
import '../utils/style.dart';
import '../widgets/chrome.dart';
import '../widgets/heritage.dart';
import '../widgets/match_figures.dart';
import '../widgets/pakida_coin.dart';

class StatsScreen extends StatelessWidget {
  final TableStore store;
  const StatsScreen(this.store, {super.key});
  @override
  Widget build(BuildContext context) {
    final match = store.lastResult;
    return PageShell(
      title: 'Statistics',
      section: '/stats',
      onForest: true,
      action: CoinBalance(store.wallet.balance),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SectionHeading('LATEST MATCH'),
          const SizedBox(height: 14),
          Container(
            decoration: TableStyle.panel(lit: true),
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                Medallion(
                  match == null
                      ? Icons.bar_chart_rounded
                      : Icons.emoji_events_outlined,
                  size: 60,
                ),
                const SizedBox(height: 12),
                Text(
                  match == null
                      ? 'No completed match'
                      : match.names[match.winner],
                  textAlign: TextAlign.center,
                  style: TableStyle.title(27),
                ),
                const SizedBox(height: 6),
                Text(
                  match == null
                      ? 'Finish a match to see your throws, moves and captures here.'
                      : '${match.vsComputer ? 'Vs Computer · ${match.difficulty.label}' : 'Pass & Play'}  ·  +${match.earned} coins',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: TableStyle.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (match != null) ...[
            MatchFigures(match),
            const SizedBox(height: 16),
            TableButton(
              'View result',
              Icons.emoji_events_outlined,
              () => Navigator.pushNamed(context, '/winner'),
              gold: true,
            ),
          ] else
            TableButton(
              'Play Now',
              Icons.play_arrow_rounded,
              () => Navigator.pushNamed(context, '/modes'),
              gold: true,
            ),
        ],
      ),
    );
  }
}
