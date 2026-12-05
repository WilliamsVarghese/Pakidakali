import 'package:material_ui/material_ui.dart';

import '../game_logic/board_path.dart';
import '../models/game_state.dart';
import '../models/match_stats.dart';
import '../services/table_store.dart';
import '../utils/style.dart';
import '../widgets/chrome.dart';
import '../widgets/counter_disc.dart';
import '../widgets/heritage.dart';

class SetupScreen extends StatefulWidget {
  final TableStore store;
  final bool vsComputer;
  const SetupScreen(this.store, {super.key, this.vsComputer = false});
  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  int count = 2, humanSeat = 0;
  Difficulty difficulty = Difficulty.medium;
  bool starting = false;
  late final names = List.generate(
    4,
    (i) => TextEditingController(text: i == 0 ? widget.store.profileName : ''),
  );
  @override
  void dispose() {
    for (final c in names) {
      c.dispose();
    }
    super.dispose();
  }

  void start() {
    if (starting) return;
    setState(() => starting = true);
    widget.store.updateGame(
      GameState.start(
        widget.vsComputer
            ? [
                names.first.text.trim().isEmpty ? 'Player 1' : names.first.text,
                for (var i = 1; i < count; i++) 'Computer $i',
              ]
            : names.take(count).map((c) => c.text).toList(),
        vsComputer: widget.vsComputer,
        difficulty: difficulty,
        humanSeat: humanSeat,
      ),
    );
    openGame(context);
  }

  Widget _choices(String title, List<Widget> options) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: TableStyle.label(TableStyle.gold)),
        const SizedBox(height: 6),
        Wrap(spacing: 8, runSpacing: 4, children: options),
      ],
    ),
  );
  Widget _choice(
    String label,
    bool selected,
    VoidCallback select, {
    Widget? avatar,
  }) => ChoiceChip(
    label: Text(label),
    selected: selected,
    avatar: avatar,
    showCheckmark: avatar == null,
    checkmarkColor: TableStyle.deep,
    labelStyle: TextStyle(
      color: selected ? TableStyle.deep : TableStyle.onForest,
    ),
    selectedColor: TableStyle.gold,
    backgroundColor: TableStyle.deep,
    onSelected: (_) => select(),
  );

  @override
  Widget build(BuildContext context) {
    if (widget.vsComputer) {
      return PageShell(
        title: 'Player vs Computer',
        onForest: true,
        width: 560,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Set the table',
              style: TableStyle.title(39, TableStyle.onForest),
            ),
            const SizedBox(height: 20),
            _choices('OPPONENTS', [
              for (var n = 1; n <= 3; n++)
                _choice(
                  '$n',
                  count == n + 1,
                  () => setState(() => count = n + 1),
                ),
            ]),
            const SectionHeading('DIFFICULTY'),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final d in Difficulty.values)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Semantics(
                        button: true,
                        selected: d == difficulty,
                        child: InkWell(
                          onTap: () => setState(() => difficulty = d),
                          child: AnimatedContainer(
                            duration: TableStyle.motion(context),
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 3,
                            ),
                            decoration: TableStyle.panel(lit: d == difficulty),
                            child: Column(
                              children: [
                                Icon(
                                  [
                                    Icons.eco_outlined,
                                    Icons.explore_outlined,
                                    Icons.workspace_premium_outlined,
                                  ][d.index],
                                  color: d == difficulty
                                      ? TableStyle.gold
                                      : TableStyle.muted,
                                ),
                                Text(d.label, style: TableStyle.title(16)),
                                Text(
                                  [
                                    'Casual moves',
                                    'Tactical play',
                                    'Looks ahead',
                                  ][d.index],
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: TableStyle.muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            _choices('YOUR TOKEN', [
              for (var seat = 0; seat < 4; seat++)
                _choice(
                  TableStyle.seatNames[seat],
                  seat == humanSeat,
                  () => setState(() => humanSeat = seat),
                  avatar: CounterDisc(size: 23, seat: seat),
                ),
            ]),
            TextField(
              controller: names.first,
              maxLength: 24,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                filled: true,
                fillColor: TableStyle.forest,
                labelText: 'Your name',
                hintText: 'Player 1',
                counterText: '',
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 14,
              runSpacing: 8,
              children: [
                for (var i = 1; i < count; i++)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CounterDisc(
                        size: 20,
                        seat: (BoardPath.seats(count)[i] + humanSeat) % 4,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Computer $i',
                        style: const TextStyle(color: TableStyle.onForest),
                      ),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 24),
            TableButton(
              'Start game',
              Icons.play_arrow_rounded,
              starting ? null : start,
              gold: true,
            ),
          ],
        ),
      );
    }
    final seats = BoardPath.seats(count);
    return PageShell(
      title: 'Game setup',
      onForest: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Set the table', style: TableStyle.title(43)),
          const SizedBox(height: 8),
          Text(
            'Choose your players and pass the device after each turn.',
            style: TextStyle(color: TableStyle.muted, height: 1.5),
          ),
          const SizedBox(height: 21),
          PaperCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('NUMBER OF PLAYERS', style: TableStyle.label()),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (var n = 2; n <= 4; n++)
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(right: n == 4 ? 0 : 8),
                          child: ChoiceChip(
                            label: Center(child: Text('$n')),
                            selected: count == n,
                            showCheckmark: false,
                            selectedColor: TableStyle.forest,
                            labelStyle: TextStyle(
                              color: count == n
                                  ? Colors.white
                                  : TableStyle.text,
                              fontWeight: FontWeight.w600,
                            ),
                            onSelected: (_) => setState(() => count = n),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
                Text('PLAYER NAMES', style: TableStyle.label()),
                const SizedBox(height: 13),
                for (var i = 0; i < count; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        CounterDisc(size: 32, seat: seats[i]),
                        const SizedBox(width: 13),
                        Expanded(
                          child: TextField(
                            controller: names[i],
                            maxLength: 24,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: i == count - 1
                                ? TextInputAction.done
                                : TextInputAction.next,
                            decoration: InputDecoration(
                              counterText: '',
                              labelText: 'Player ${i + 1}',
                              hintText: TableStyle.seatNames[seats[i]],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: TableButton(
              'Start game',
              Icons.play_arrow_rounded,
              starting ? null : start,
              gold: true,
            ),
          ),
        ],
      ),
    );
  }
}
