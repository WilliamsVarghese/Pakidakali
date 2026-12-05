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
import '../widgets/player_panel.dart';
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
  bool bonus = false;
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
      bonus = false;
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
      bonus = !result.state.won && result.state.active == shown.active;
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
            bonus = false;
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
        : _ThrowPanel(
            game: shown,
            spin: spin,
            busy: busy,
            moving: selected != null || captured.isNotEmpty,
            bonus: bonus,
            onRoll: roll,
          );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) pause();
      },
      child: TickerMode(
        enabled: !menuOpen,
        child: PageShell(
          title: 'Game table',
          width: 900,
          backIcon: Icons.pause_rounded,
          backLabel: 'Pause',
          padding: const EdgeInsets.fromLTRB(7, 8, 7, 16),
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
                  box.maxWidth >= 600 && viewport.width > viewport.height;
              final count = shown.players.length;
              final table = Column(
                children: [
                  TableSeats(
                    shown,
                    count == 2
                        ? [1]
                        : count == 3
                        ? [1, 2]
                        : [2, 3],
                  ),
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: wide ? 510 : viewport.height * .63,
                    ),
                    child: board,
                  ),
                  TableSeats(shown, count == 4 ? [0, 1] : [0]),
                ],
              );
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(5, 0, 5, 8),
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 10,
                      runSpacing: 3,
                      children: [
                        Text(
                          shown.vsComputer
                              ? 'VS COMPUTER · ${shown.difficulty.label.toUpperCase()}'
                              : 'PASS & PLAY',
                          style: TableStyle.label(TableStyle.gold),
                        ),
                        Text(
                          'Turn ${shown.turn}  ·  ${shown.stats.captures} captures',
                          style: const TextStyle(
                            fontSize: 12,
                            color: TableStyle.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (wide)
                    Row(
                      children: [
                        Expanded(flex: 5, child: table),
                        const SizedBox(width: 18),
                        Expanded(flex: 3, child: controls),
                      ],
                    )
                  else ...[
                    table,
                    const SizedBox(height: 9),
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
  final bool busy, moving, bonus;
  final VoidCallback onRoll;
  const _ThrowPanel({
    required this.game,
    required this.spin,
    required this.busy,
    required this.onRoll,
    required this.moving,
    required this.bonus,
  });
  @override
  Widget build(BuildContext context) {
    final score = game.lastThrow?.score;
    final rolling = busy && !moving;
    final label = rolling
        ? 'Throwing cowries...'
        : moving
        ? 'Moving a token...'
        : game.current.isComputer
        ? 'Computer is thinking...'
        : game.choosing
        ? 'Tap a lit token or gold square.'
        : bonus
        ? 'Bonus throw · Go again'
        : game.message.contains('No legal move')
        ? 'No legal move · Turn passed'
        : 'Throw to begin your turn.';
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: TableStyle.panel(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('COWRIE THROW', style: TableStyle.label(TableStyle.gold)),
              const SizedBox(width: 10),
              const Expanded(child: Divider(color: TableStyle.line)),
              const SizedBox(width: 7),
              const Rosette(size: 14),
            ],
          ),
          Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: AnimatedBuilder(
                      animation: spin,
                      builder: (ctx, _) => Cowries(
                        roll: game.lastThrow,
                        motion:
                            MediaQuery.disableAnimationsOf(ctx) ||
                                spin.value == 1
                            ? 0
                            : spin.value,
                      ),
                    ),
                  ),
                ),
              ),
              AnimatedSwitcher(
                duration: TableStyle.motion(context),
                child: Text(
                  rolling
                      ? '…'
                      : score == null
                      ? '—'
                      : score == 4
                      ? 'Chowka · 4'
                      : score == 8
                      ? 'Baara · 8'
                      : '$score',
                  key: ValueKey((rolling, score, game.stats.throws)),
                  style: TableStyle.title(25, TableStyle.gold),
                ),
              ),
            ],
          ),
          Semantics(
            liveRegion: true,
            child: AnimatedSwitcher(
              duration: TableStyle.motion(context, 150),
              child: Text(
                bonus && game.current.isComputer && !busy
                    ? 'Bonus throw · Computer is thinking...'
                    : label,
                key: ValueKey(label),
                textAlign: TextAlign.center,
                style: const TextStyle(color: TableStyle.paper, fontSize: 14),
              ),
            ),
          ),
          if (!game.current.isComputer && !game.choosing && !game.won) ...[
            const SizedBox(height: 6),
            TableButton(
              'Throw Cowries',
              Icons.casino_outlined,
              busy ? null : onRoll,
              gold: true,
            ),
          ],
        ],
      ),
    );
  }
}
