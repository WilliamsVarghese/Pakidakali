import 'package:material_ui/material_ui.dart';

import '../game_logic/board_path.dart';
import '../models/game_state.dart';
import '../services/table_store.dart';
import '../utils/style.dart';
import '../widgets/chrome.dart';
import '../widgets/wooden_board.dart';

class SetupScreen extends StatefulWidget {
  final TableStore store;
  const SetupScreen(this.store, {super.key});
  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  int count = 2;
  bool starting = false;
  final names = List.generate(4, (_) => TextEditingController());
  @override
  void dispose() {
    for (final c in names) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> start() async {
    if (starting) return;
    setState(() => starting = true);
    if (widget.store.canContinue &&
        !await confirmAction(
          context,
          'Start a new game?',
          'Starting a new game replaces the saved match on this device.',
          'Start new game',
        )) {
      if (mounted) setState(() => starting = false);
      return;
    }
    if (!mounted) return;
    await widget.store.save(
      GameState.start(names.take(count).map((c) => c.text).toList()),
    );
    if (mounted) openGame(context);
  }

  @override
  Widget build(BuildContext context) {
    final seats = BoardPath.seats(count);
    return PageShell(
      title: 'Game setup',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Set the table', style: TableStyle.title(43)),
          const SizedBox(height: 8),
          const Text(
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
                        CounterDisc(
                          size: 32,
                          color: TableStyle.seats[seats[i]],
                        ),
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
            ),
          ),
        ],
      ),
    );
  }
}
