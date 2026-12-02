import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../game_logic/computer_player.dart';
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
  final GameState initialGame;
  const GameScreen(this.store, {super.key, required this.initialGame});
  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late GameState shown;
  late final AnimationController spin;
  final random = Random();
  bool busy = false, menuOpen = false;
  bool settling = false;
  bool resultWriteFailed = false;
  Timer? _computerTimer;
  Timer? _stepTimer;
  Completer<void>? _stepDone;
  bool _atTable = false;
  int _generation = 0;
  Completer<void>? _resumeSignal;
  bool get _running =>
      _atTable &&
      !menuOpen &&
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;

  // Navigation, lifecycle and the pause menu share one animation gate.
  void _refreshActivity() {
    if (!_running && spin.isAnimating) spin.stop(canceled: false);
    if (_running) _releaseWaiters();
    _scheduleComputer();
  }

  void _releaseWaiters() {
    _resumeSignal?.complete();
    _resumeSignal = null;
  }

  Future<bool> _ready(int generation) async {
    while (mounted && generation == _generation && !_running) {
      await (_resumeSignal ??= Completer<void>()).future;
    }
    return mounted && generation == _generation;
  }

  Future<void> _stepDelay(Duration duration) {
    final done = _stepDone = Completer<void>();
    _stepTimer = Timer(duration, () {
      _stepDone = null;
      done.complete();
    });
    return done.future;
  }

  void _invalidateTurn() {
    _generation++;
    _stepTimer?.cancel();
    _stepDone?.complete();
    _stepDone = null;
    _computerTimer?.cancel();
    spin.stop(canceled: false);
    _releaseWaiters();
  }

  int? selected, progress;
  List<Capture> captured = [];
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    shown = widget.initialGame;
    spin = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 670),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _atTable = ModalRoute.isCurrentOf(context) ?? false;
    _refreshActivity();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      _refreshActivity();

  bool get _computerCanAct =>
      mounted && _running && !busy && !shown.won && shown.current.isComputer;

  // Roll and move in separate steps so the player can see the throw. Reuse
  // the same shell and movement animations as a human turn.
  void _scheduleComputer() {
    _computerTimer?.cancel();
    if (!_computerCanAct) return;
    _computerTimer = Timer(const Duration(milliseconds: 650), () {
      if (!_computerCanAct || ModalRoute.of(context)?.isCurrent != true) return;
      if (shown.choosing) {
        move(ComputerPlayer.chooseToken(shown));
      } else {
        roll();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _invalidateTurn();
    spin.dispose();
    super.dispose();
  }

  Future<void> roll() async {
    if (busy || menuOpen || shown.choosing || shown.won) return;
    final generation = _generation;
    final next = GameRules.throwShells(shown, ShellThrow.random(random));
    setState(() {
      busy = true;
      captured = [];
    });
    widget.store.updateGame(next);
    widget.store.feedback('shells');
    try {
      spin.value = 0;
      while (spin.value < 1) {
        if (!await _ready(generation)) return;
        await spin.forward().orCancel;
      }
    } on TickerCanceled {
      return;
    }
    if (await _ready(generation)) {
      setState(() {
        shown = next;
        busy = false;
      });
      _scheduleComputer();
    }
  }

  Future<void> move(int token) async {
    if (busy || menuOpen || !GameRules.legalTokens(shown).contains(token)) {
      return;
    }
    final generation = _generation;
    final result = GameRules.move(shown, token);
    final start = shown.current.tokens[token].progress;
    setState(() {
      busy = true;
      selected = token;
      progress = start;
      captured = [];
    });
    widget.store.updateGame(result.state);
    widget.store.feedback('move');
    await _stepDelay(const Duration(milliseconds: 150));
    for (var step = start + 1; step <= result.destination; step++) {
      if (!await _ready(generation)) return;
      setState(() => progress = step);
      await _stepDelay(const Duration(milliseconds: 125));
    }
    if (!await _ready(generation)) return;
    setState(() {
      shown = result.state;
      captured = result.captures;
      selected = null;
      progress = null;
    });
    if (captured.isNotEmpty) {
      widget.store.feedback('capture');
      await _stepDelay(const Duration(milliseconds: 470));
    }
    if (!await _ready(generation) || !mounted) return;
    setState(() {
      busy = false;
      captured = [];
    });
    if (shown.won) {
      await _finish();
    } else {
      _scheduleComputer();
    }
  }

  Future<void> _finish() async {
    if (settling) return;
    settling = true;
    final recorded = await widget.store.completeGame(shown);
    if (!mounted) return;
    if (recorded) {
      widget.store.feedback('win');
      Navigator.pushReplacementNamed(context, '/winner');
    } else {
      setState(() {
        settling = false;
        resultWriteFailed = true;
      });
    }
  }

  Future<void> pause() async {
    if (menuOpen || settling) return;
    setState(() => menuOpen = true);
    _refreshActivity();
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
            ('Main Menu', Icons.home_outlined, 'home'),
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
        if (!mounted) return;
        _invalidateTurn();
        widget.store.restart(shown);
        if (mounted) {
          setState(() {
            busy = false;
            shown = widget.store.game!;
            selected = null;
            progress = null;
            captured = [];
            resultWriteFailed = false;
            spin.reset();
          });
        }
      }
    } else if (action == 'settings' || action == 'rules') {
      await Navigator.pushNamed(context, '/$action');
    } else if (action == 'home') {
      final leave = await confirmAction(
        context,
        'Leave Game?',
        'Your current game progress will be lost. Are you sure you want to leave?',
        'Leave Game',
      );
      if (!mounted) return;
      if (leave) {
        // Keep the outgoing route paused through its removal transition.
        _invalidateTurn();
        widget.store.discardGame();
        openHome(context);
        return;
      }
    }
    if (!mounted) return;
    setState(() => menuOpen = false);
    _refreshActivity();
  }

  @override
  Widget build(BuildContext context) {
    final board = WoodenBoard(
      game: shown,
      style: widget.store.wallet.equipped,
      selected: selected,
      movingProgress: progress,
      captured: captured,
      onToken: busy || shown.current.isComputer ? null : move,
    );
    final controls = resultWriteFailed
        ? TableButton('Retry saving result', Icons.refresh, _finish, gold: true)
        : _ThrowPanel(game: shown, spin: spin, busy: busy, onRoll: roll);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) pause();
      },
      child: TickerMode(
        enabled: !menuOpen,
        child: PageShell(
          title: 'Game table',
          width: 1000,
          onForest: true,
          back: pause,
          action: RoundAction(
            Icons.settings_outlined,
            'Settings',
            busy || settling
                ? null
                : () => Navigator.pushNamed(context, '/settings'),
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
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: TableStyle.gold),
                    ),
                    child: CounterDisc(size: 38, seat: shown.current.seat),
                  ),

                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              shown.current.isComputer
                                  ? Icons.smart_toy_outlined
                                  : Icons.person_outline_rounded,
                              size: 17,
                              color: TableStyle.gold,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'TURN ${shown.turn.toString().padLeft(2, '0')}',
                                style: TableStyle.label(TableStyle.gold),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          shown.current.isComputer
                              ? '${shown.difficulty.label} difficulty'
                              : 'Your turn',
                          style: const TextStyle(color: TableStyle.onForest),
                        ),
                        Text(
                          shown.current.name,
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
      ),
    );
  }
}

class _ThrowPanel extends StatelessWidget {
  final GameState game;
  final Animation<double> spin;
  final bool busy;
  final VoidCallback onRoll;
  const _ThrowPanel({
    required this.game,
    required this.spin,
    required this.busy,
    required this.onRoll,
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
        if (game.current.isComputer)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Semantics(
              liveRegion: true,
              child: Text(
                !busy
                    ? 'Computer is thinking...'
                    : game.choosing
                    ? 'Moving a token...'
                    : 'Throwing cowries...',
                style: const TextStyle(color: TableStyle.onForest),
              ),
            ),
          )
        else if (!game.choosing) ...[
          Semantics(
            liveRegion: true,
            label: game.message,
            child: const SizedBox.shrink(),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: TableButton(
              busy ? 'Please wait…' : 'Throw shells',
              Icons.casino_outlined,
              busy ? null : onRoll,
              gold: true,
            ),
          ),
        ],
      ],
    ),
  );
}
