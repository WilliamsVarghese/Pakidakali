import 'package:material_ui/material_ui.dart';

import '../utils/style.dart';
import '../widgets/chrome.dart';
import '../widgets/shells.dart';
import '../game_logic/shell_throw.dart';

class RulesScreen extends StatelessWidget {
  const RulesScreen({super.key});
  @override
  Widget build(BuildContext context) => PageShell(
    title: 'How to play',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('A race to the lotus', style: TableStyle.title(39)),
        const SizedBox(height: 9),
        const Text(
          'Be the first to bring all four of your tokens to the center of the board.',
          style: TextStyle(color: TableStyle.muted, height: 1.5),
        ),
        const SizedBox(height: 18),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('The cowrie throw', style: TableStyle.title(25)),
              const SizedBox(height: 8),
              const Text(
                'Count shells with their mouths facing up. Four closed shells score eight.',
              ),
              const SizedBox(height: 12),
              for (final mask in [1, 3, 7, 15, 0])
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Cowries(roll: ShellThrow(mask)),
                    Text(
                      '${ShellThrow(mask).score} ${mask == 1 ? 'step' : 'steps'}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: TableStyle.forest,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        const PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Rule(
                'Enter the board',
                'Throw 1, 4 or 8 to place a reserve token on your crossed starting square. Entry uses the whole throw. You can also move a token already on the board.',
              ),
              _Rule(
                'Follow your route',
                'Tap a highlighted token or its outlined destination square. Travel counterclockwise around the outer ring, turn into the inner ring just before your start, then travel clockwise toward the lotus.',
              ),
              _Rule(
                'Capture and throw again',
                'Land on an opponent to return all opposing tokens on that square to their reserves. Every crossed square and the center are safe. A capture or a throw of 4 or 8 earns one extra turn.',
              ),
              _Rule(
                'Finish exactly',
                'You need the exact number of steps to reach the center. If no token can move, the turn passes automatically, including on a 4 or 8.',
                last: true,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Rule extends StatelessWidget {
  final String title, body;
  final bool last;
  const _Rule(this.title, this.body, {this.last = false});
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: last ? 0 : 19),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TableStyle.title(22)),
        const SizedBox(height: 6),
        Text(
          body,
          style: const TextStyle(height: 1.5, color: TableStyle.muted),
        ),
      ],
    ),
  );
}
