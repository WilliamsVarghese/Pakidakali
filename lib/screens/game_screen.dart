import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../game_logic/game_rules.dart';
import '../game_logic/shell_throw.dart';
import '../models/game_state.dart';
import '../services/table_store.dart';
import '../utils/style.dart';
import '../widgets/chrome.dart';
import '../widgets/ornament.dart';
import '../widgets/shells.dart';
import '../widgets/counter_disc.dart';
import '../widgets/wooden_board.dart';

class GameScreen extends StatefulWidget {
  final TableStore store;
  const GameScreen(this.store, {super.key});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  late GameState shown;
  late final AnimationController spin;
  final random = Random();
  bool busy = false, menuOpen = false;
  int? selected, progress;
  List<Capture> captured = [];
  @override
  void initState() {
    super.initState();
    shown = widget.store.game!;
    spin = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 670),
    );
  }

  @override
  void dispose() {
    spin.dispose();
    super.dispose();
  }

  Future<void> roll() async {
    if (busy || menuOpen || shown.choosing || shown.won) return;
    final next = GameRules.throwShells(shown, ShellThrow.random(random));
    setState(() {
      busy = true;
      captured = [];
    });
    // Commit before the animation so a suspended game resumes at a stable turn.
    final saved = widget.store.save(next);
    widget.store.feedback('shells');
    try {
      await spin.forward(from: 0).orCancel;
    } on TickerCanceled {
      return;
    }
    await saved;
    if (mounted) {
      setState(() {
        shown = next;
        busy = false;
      });
    }
  }

  Future<void> move(int token) async {
    if (busy || menuOpen || !GameRules.legalTokens(shown).contains(token)) {
      return;
    }
    final result = GameRules.move(shown, token);
    final start = shown.current.tokens[token].progress;
    setState(() {
      busy = true;
      selected = token;
      progress = start;
      captured = [];
    });
    final saved = widget.store.save(result.state);
    widget.store.feedback('move');
    await Future<void>.delayed(const Duration(milliseconds: 150));
    for (var step = start + 1; step <= result.destination; step++) {
      if (!mounted) return;
      setState(() => progress = step);
      await Future<void>.delayed(const Duration(milliseconds: 125));
    }
    if (!mounted) return;
    setState(() {
      shown = result.state;
      captured = result.captures;
      selected = null;
      progress = null;
    });
    if (captured.isNotEmpty) {
      widget.store.feedback('capture');
      await Future<void>.delayed(const Duration(milliseconds: 470));
    }
    await saved;
    if (!mounted) return;
    setState(() {
      busy = false;
      captured = [];
    });
    if (shown.won) {
      widget.store.feedback('win');
      Navigator.pushReplacementNamed(context, '/winner');
    }
  }

  Future<void> pause() async {
    if (busy || menuOpen) return;
    menuOpen = true;
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text('Game paused', style: TableStyle.title(30)),
        children: [
          for (final item in [
            ('Resume game', Icons.play_arrow_rounded, 'resume'),
            ('How to play', Icons.menu_book_outlined, 'rules'),
            ('Settings', Icons.tune_rounded, 'settings'),
            ('Restart game', Icons.restart_alt_rounded, 'restart'),
            ('Return to home', Icons.home_outlined, 'home'),
          ])
            SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, item.$3),
              child: Row(
                children: [
                  Icon(item.$2, color: TableStyle.forest),
                  const SizedBox(width: 14),
                  Flexible(child: Text(item.$1)),
                ],
              ),
            ),
        ],
      ),
    );
    if (!mounted) return;
    if (action == 'restart') {
      if (await confirmAction(
        context,
        'Restart this game?',
        'All four tokens for each player will return to their reserves.',
        'Restart',
      )) {
        await widget.store.restart();
        if (mounted) {
          setState(() {
            shown = widget.store.game!;
            selected = null;
            progress = null;
            captured = [];
            spin.reset();
          });
        }
      }
    } else if (action == 'settings' || action == 'rules') {
      await Navigator.pushNamed(context, '/$action');
    } else if (action == 'home') {
      Navigator.popUntil(context, ModalRoute.withName('/home'));
    }
    menuOpen = false;
  }

  @override
  Widget build(BuildContext context) {
    final board = WoodenBoard(
      game: shown,
      selected: selected,
      movingProgress: progress,
      captured: captured,
      onToken: busy ? null : move,
    );
    final controls = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _ThrowPanel(
          game: shown,
          spin: spin,
          busy: busy,
          onRoll: roll,
          onMove: move,
        ),
        const SizedBox(height: 13),
        _Players(shown),
        ListenableBuilder(
          listenable: widget.store,
          builder: (ctx, _) => widget.store.saveFailed
              ? const Padding(
                  padding: EdgeInsets.only(top: 8),
                  child: Text(
                    'Device storage is unavailable. Keep the app open to continue this match.',
                    style: TextStyle(color: TableStyle.onForest),
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) pause();
      },
      child: PageShell(
        title: 'Game table',
        width: 1000,
        onForest: true,
        back: pause,
        action: RoundAction(
          Icons.pause_rounded,
          'Pause game',
          pause,
          onForest: true,
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            final viewport = MediaQuery.sizeOf(context);
            final wide =
                box.maxWidth >= 740 ||
                (box.maxWidth >= 600 && viewport.width > viewport.height);
            final heading = Row(
              children: [
                CounterDisc(size: 38, seat: shown.current.seat),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TURN ${shown.turn.toString().padLeft(2, '0')}',
                        style: TableStyle.label(TableStyle.gold),
                      ),
                      Text(
                        '${shown.current.name}’s turn',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TableStyle.title(
                          wide ? 39 : 30,
                          TableStyle.onForest,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                heading,
                const SizedBox(height: 18),
                if (wide)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 6, child: board),
                      const SizedBox(width: 25),
                      Expanded(flex: 4, child: controls),
                    ],
                  )
                else ...[
                  board,
                  const SizedBox(height: 21),
                  controls,
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ThrowPanel extends StatelessWidget {
  final GameState game;
  final Animation<double> spin;
  final bool busy;
  final VoidCallback onRoll;
  final ValueChanged<int> onMove;
  const _ThrowPanel({
    required this.game,
    required this.spin,
    required this.busy,
    required this.onRoll,
    required this.onMove,
  });
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(19),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xff214b3d), TableStyle.deep],
      ),
      border: Border.all(color: const Color(0xff65705a)),
      borderRadius: BorderRadius.circular(19),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('COWRIE THROW', style: TableStyle.label(TableStyle.gold)),
            const SizedBox(width: 12),
            const Expanded(child: Divider(color: Color(0x4dbb9c68))),
            const SizedBox(width: 8),
            const Rosette(size: 19, color: Color(0xffc9aa74)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            AnimatedBuilder(
              animation: spin,
              builder: (ctx, _) => Cowries(
                roll: game.lastThrow,
                motion: spin.value == 1 ? 0 : spin.value,
              ),
            ),
            const Spacer(),
            if (game.lastThrow != null)
              Text(
                '${game.lastThrow!.score}',
                style: TableStyle.title(43, TableStyle.gold),
              ),
          ],
        ),
        const SizedBox(height: 7),
        Semantics(
          liveRegion: true,
          child: Text(
            game.message,
            style: const TextStyle(color: Color(0xffe6e8dc), height: 1.4),
          ),
        ),
        const SizedBox(height: 14),
        if (!game.choosing)
          SizedBox(
            width: double.infinity,
            child: TableButton(
              busy ? 'Please wait…' : 'Throw shells',
              Icons.casino_outlined,
              busy ? null : onRoll,
              gold: true,
            ),
          )
        else
          Wrap(
            spacing: 6,
            runSpacing: 5,
            children: [
              for (final id in GameRules.legalTokens(game))
                ActionChip(
                  onPressed: busy ? null : () => onMove(id),
                  backgroundColor: TableStyle.paper,
                  avatar: CounterDisc(size: 18, seat: game.current.seat),
                  label: Text('Token ${id + 1}'),
                ),
            ],
          ),
      ],
    ),
  );
}

class _Players extends StatelessWidget {
  final GameState game;
  const _Players(this.game);
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: BoxDecoration(
      color: TableStyle.deep,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: TableStyle.forestLine),
    ),
    padding: const EdgeInsets.fromLTRB(16, 15, 16, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('PLAYERS', style: TableStyle.label(TableStyle.gold)),
        const SizedBox(height: 7),
        for (final player in game.players)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                CounterDisc(size: 24, seat: player.seat),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    player.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: TableStyle.onForest,
                      fontWeight: player.seat == game.current.seat
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ),
                Text(
                  '${player.finishedCount}/4 finished',
                  style: const TextStyle(
                    fontSize: 13,
                    color: TableStyle.mutedOnForest,
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
