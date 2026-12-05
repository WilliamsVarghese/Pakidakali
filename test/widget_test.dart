import 'dart:convert';

import 'package:chowka_bara/game_logic/game_rules.dart';
import 'package:chowka_bara/game_logic/board_path.dart';
import 'package:chowka_bara/widgets/wooden_board.dart';
import 'package:chowka_bara/widgets/themed_board.dart';
import 'package:chowka_bara/game_logic/shell_throw.dart';
import 'package:chowka_bara/main.dart';
import 'package:chowka_bara/models/board_style.dart';
import 'package:chowka_bara/models/game_state.dart';
import 'package:chowka_bara/models/completed_match.dart';
import 'package:chowka_bara/services/table_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

Future<TableStore> launch(
  WidgetTester tester,
  Size size, {
  GameState? game,
}) async {
  SharedPreferencesAsyncPlatform.instance =
      InMemorySharedPreferencesAsync.withData({
        'settings.v1': jsonEncode({
          'sound': false,
          'music': false,
          'vibration': false,
        }),
      });
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final store = TableStore();
  await tester.pumpWidget(ChowkaBaraApp(store: store));
  await tester.pump(const Duration(milliseconds: 1200));
  await tester.pumpAndSettle();
  if (game != null) {
    store.updateGame(game);
    Navigator.of(tester.element(find.text('Play Now')))
        .pushNamedAndRemoveUntil('/game', (_) => false);
    await tester.pumpAndSettle();
  }
  return store;
}

Future<void> tapText(WidgetTester tester, String label) async {
  final target = find.text(label).last;
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'mobile shop previews, purchases, equips and uses the board in a fresh match',
    (tester) async {
      final store = await launch(tester, const Size(360, 780));
      await tapText(tester, 'Shop');
      final card = find.byKey(const ValueKey('walnut'));
      final classic = find.byKey(const ValueKey('classic'));
      expect(tester.getTopLeft(card).dy, tester.getTopLeft(classic).dy);
      await tester.tap(find.bySemanticsLabel('Preview Royal Walnut'));
      await tester.pumpAndSettle();
      expect(find.text(BoardStyle.walnut.description), findsOneWidget);
      await tapText(tester, 'Buy · 250');
      await tapText(tester, 'Cancel');
      expect(store.wallet.balance, 500);
      await tester.tap(find.descendant(of: card, matching: find.text('Buy')));
      await tester.pumpAndSettle();
      await tapText(tester, 'Buy board');
      final preview = tester.getSize(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.byType(ThemedBoard),
        ),
      );
      expect(preview.width, preview.height);
      await tapText(tester, 'Equip now');
      expect(store.wallet.balance, 250);
      expect(store.wallet.equipped, BoardStyle.walnut);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Play Now');
      await tapText(tester, 'Pass & Play');
      await tapText(tester, 'Start game');
      expect(
        tester.widget<WoodenBoard>(find.byType(WoodenBoard)).style,
        BoardStyle.walnut,
      );
      expect(tester.takeException(), isNull);
    },
  );
  for (final phase in ['thinking', 'shells', 'moving', 'capture', 'bonus']) {
    testWidgets('leaving during computer $phase removes the only game route', (
      tester,
    ) async {
      final base = GameState.start(['Mira', 'Computer'], vsComputer: true);
      final moving =
          phase == 'moving' || phase == 'capture' || phase == 'bonus';
      final target = BoardPath.routes[2][1];
      final game = GameState(
        stats: base.stats,
        players: [
          base.players.first.withPositions({
            if (phase == 'capture') 0: BoardPath.routes[0].indexOf(target),
          }),
          base.players.last.withPositions({
            0: phase == 'bonus' ? -1 : 0,
            1: 24,
            2: 24,
            3: 24,
          }),
        ],
        active: 1,
        choosing: moving,
        lastThrow: moving ? ShellThrow(phase == 'bonus' ? 15 : 1) : null,
      );
      final store = await launch(tester, const Size(1100, 820), game: game);
      WoodenBoard board() =>
          tester.widget<WoodenBoard>(find.byType(WoodenBoard));
      if (phase != 'thinking') {
        await tester.pump(const Duration(milliseconds: 660));
        await tester.pump();
      }
      if (phase == 'shells') {
        expect(store.game!.stats.throws, 1);
        expect(find.text('Throwing cowries...'), findsOneWidget);
      } else if (moving) {
        expect(board().selected, 0);
        if (phase != 'moving') {
          await tester.pump(const Duration(milliseconds: 150));
          await tester.pump(const Duration(milliseconds: 125));
          await tester.pump();
          if (phase == 'capture') expect(board().captured, isNotEmpty);
          if (phase == 'bonus') {
            expect(store.game!.current.isComputer, isTrue);
            expect(store.game!.message, contains('Throw again'));
          }
        }
      }
      await tester.tap(find.byTooltip('Pause'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Main Menu');
      final snapshot = store.game!.toJson();
      await tester.pump(const Duration(seconds: 3));
      expect(store.game!.toJson(), snapshot);
      await tapText(tester, 'Leave Game');
      final home = tester.element(find.text('Play Now'));
      expect(ModalRoute.of(home)!.settings.name, '/home');
      expect(Navigator.of(home).canPop(), isFalse);
      expect(store.game, isNull);
      expect(store.lastResult, isNull);
      // Start a different match while an obsolete callback could still be due.
      await tapText(tester, 'Play Now');
      await tapText(tester, 'Pass & Play');
      await tapText(tester, 'Start game');
      await tester.pump(const Duration(seconds: 3));
      expect(store.game!.turn, 1);
      expect(store.game!.stats.moves + store.game!.stats.throws, 0);
      expect(tester.takeException(), isNull);
    });
  }

  for (final completed in [true, false]) {
    test(
      'migrates only completed legacy statistics (completed=$completed)',
      () async {
        final initial = GameState.start(['Mira', 'Dev']);
        final ready = GameState(
          players: [
            initial.players.first.withPositions({0: 23, 1: 24, 2: 24, 3: 24}),
            initial.players.last,
          ],
          stats: initial.stats,
        );
        final pending = GameRules.throwShells(ready, ShellThrow(1));
        final result = GameRules.move(pending, 0).state;
        SharedPreferencesAsyncPlatform.instance =
            InMemorySharedPreferencesAsync.withData({
              'match.v1': jsonEncode((completed ? result : pending).toJson()),
              'settings.v1': '{"sound":false,"music":false,"vibration":false}',
              'profile.name': 'Mira',
            });
        final store = TableStore();
        await store.load();
        expect(await SharedPreferencesAsync().containsKey('match.v1'), isFalse);
        expect(store.game, isNull);
        expect(store.profileName, 'Mira');
        expect(store.vibration, isFalse);
        if (completed) {
          expect(
            store.lastResult!.toJson(),
            CompletedMatch.fromGame(result).toJson(),
          );
        } else {
          expect(store.lastResult, isNull);
          store.updateGame(result);
          await store.completeGame(result);
        }
        store.updateGame(initial);
        store.discardGame();
        final reopened = TableStore();
        await reopened.load();
        expect(reopened.game, isNull);
        expect(
          reopened.lastResult!.toJson(),
          CompletedMatch.fromGame(result).toJson(),
        );
        expect(await SharedPreferencesAsync().containsKey('match.v1'), isFalse);
      },
    );
  }

  testWidgets('empty game route resolves to a named home', (tester) async {
    final store = await launch(tester, const Size(390, 844));
    final nav = Navigator.of(tester.element(find.text('Play Now')));
    nav.pushNamedAndRemoveUntil('/game', (_) => false);
    await tester.pumpAndSettle();
    final home = tester.element(find.text('Play Now'));
    expect(ModalRoute.of(home)!.settings.name, '/home');
    expect(nav.canPop(), isFalse);
    expect(store.game, isNull);
  });

  testWidgets(
    'home starts an offline computer match and preserves the opponent on restart',
    (tester) async {
      final store = await launch(tester, const Size(360, 780));
      await tapText(tester, 'Play Now');
      await tapText(tester, 'Player vs Computer');
      await tapText(tester, '3');
      await tapText(tester, 'Hard');
      await tapText(tester, 'Jade');
      expect(find.byType(TextField), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'Meera');
      await tapText(tester, 'Start game');
      expect(store.game!.current.name, 'Meera');
      expect(store.game!.current.isComputer, isFalse);
      expect(store.game!.players.last.isComputer, isTrue);
      store.restart(store.game!);
      final restored = TableStore();
      await restored.load();
      expect(restored.game, isNull);
      expect(store.game!.players.last.isComputer, isTrue);
      expect(store.game!.current.name, 'Meera');
      expect(store.game!.players.map((p) => p.name), [
        'Meera',
        'Computer 1',
        'Computer 2',
        'Computer 3',
      ]);
      expect(store.game!.difficulty.name, 'hard');
      expect(store.game!.players.map((p) => p.seat), [1, 2, 3, 0]);
      expect(store.game!.stats.throws, 0);
    },
  );

  testWidgets(
    'computer plays a pending throw, finishes its token and wins autonomously',
    (tester) async {
      final start = GameState.start(['Meera', 'Computer'], vsComputer: true);
      final near = GameState(
        players: [
          start.players.first,
          start.players.last.withPositions({0: 23, 1: 24, 2: 24, 3: 24}),
        ],
        active: 1,
      );
      final pending = GameRules.throwShells(near, ShellThrow(1));
      final store = await launch(tester, const Size(390, 844), game: pending);
      expect(find.text('Throw Cowries'), findsNothing);
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 2));
      expect(store.game!.choosing, isTrue);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      for (var i = 0; i < 16; i++) {
        await tester.pump(const Duration(milliseconds: 150));
      }
      await tester.pumpAndSettle();
      expect(store.lastResult!.winner, 1);
      expect(store.lastResult!.earned, 10);
      expect(store.game, isNull);
      expect(find.text('YOU LOST'), findsOneWidget);
      expect(find.text('Computer'), findsOneWidget);
      await tapText(tester, 'Main Menu');
      await tapText(tester, 'View result');
      expect(find.text('+10 Pakida Coins'), findsOneWidget);
      expect(store.wallet.balance, 510);
    },
  );

  testWidgets('computer throws automatically on its unrolled turn', (
    tester,
  ) async {
    final start = GameState.start(['Meera', 'Computer'], vsComputer: true);
    final store = await launch(
      tester,
      const Size(390, 844),
      game: GameState(players: start.players, active: 1),
    );
    for (var i = 0; i < 15; i++) {
      await tester.pump(const Duration(milliseconds: 180));
    }
    expect(store.game!.lastThrow, isNotNull);
    expect(store.game!.turn, greaterThan(1));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets(
    'pause during a computer move and restart cancels the in-flight turn',
    (tester) async {
      final start = GameState.start([
        'Riya',
        'Computer 1',
        'Computer 2',
      ], vsComputer: true);
      final pending = GameState(
        players: [
          start.players.first,
          start.players[1].withPositions({0: 2}),
          start.players[2],
        ],
        active: 1,
        lastThrow: ShellThrow(7),
        choosing: true,
      );
      final store = await launch(tester, const Size(390, 844), game: pending);
      await tester.pump(const Duration(milliseconds: 660));
      expect(
        store.game!.turn,
        2,
      ); // Engine committed; movement is still animating.
      await tester.tap(find.byTooltip('Pause'));
      await tester.pumpAndSettle();
      expect(find.text('Game paused'), findsOneWidget);
      final saved = store.game!.toJson();
      await tester.pump(const Duration(seconds: 3));
      expect(store.game!.toJson(), saved);
      await tapText(tester, 'Restart game');
      await tapText(tester, 'Restart');
      await tester.pump(const Duration(seconds: 3));
      expect(store.game!.turn, 1);
      expect(store.game!.current.name, 'Riya');
      expect(store.game!.stats.throws, 0);
      expect(
        store.game!.players.every((p) => p.tokens.every((t) => t.atHome)),
        isTrue,
      );
    },
  );

  testWidgets(
    'two adjacent computer seats hand off automatically after a move',
    (tester) async {
      final base = GameState.start([
        'Human',
        'Computer 1',
        'Computer 2',
      ], vsComputer: true);
      final pending = GameState(
        players: [
          base.players.first,
          base.players[1].withPositions({0: 0}),
          base.players.last,
        ],
        active: 1,
        lastThrow: ShellThrow(3),
        choosing: true,
        stats: base.stats,
      );
      final store = await launch(tester, const Size(390, 844), game: pending);
      for (var i = 0; i < 35 && store.game!.stats.throws == 0; i++) {
        await tester.pump(const Duration(milliseconds: 120));
      }
      expect(store.game!.players[1].tokens.first.progress, 2);
      expect(store.game!.stats.moves, 1);
      expect(store.game!.stats.throws, 1);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
    },
  );

  testWidgets('home profile persists and supplies the first seat', (
    tester,
  ) async {
    await launch(tester, const Size(360, 780));
    expect(find.text('How to play'), findsNothing);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tapText(tester, 'How to play');
    expect(find.text('A race to the lotus'), findsOneWidget);
    for (var i = 0; i < 2; i++) {
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.byTooltip('Player profile'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Riya');
    await tapText(tester, 'Save profile');
    expect(find.text('Riya'), findsOneWidget);
    final reloaded = TableStore();
    await reloaded.load();
    expect(reloaded.profileName, 'Riya');
    await tapText(tester, 'Play Now');
    await tapText(tester, 'Pass & Play');
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller!.text,
      'Riya',
    );
  });
  testWidgets(
    'phone starts a named three-player game and resumes after pausing',
    (tester) async {
      final store = await launch(tester, const Size(360, 780));
      await tapText(tester, 'Play Now');
      await tapText(tester, 'Pass & Play');
      await tapText(tester, '3');
      expect(find.byType(TextField), findsNWidgets(3));
      await tester.enterText(find.byType(TextField).first, 'Meera');
      await tapText(tester, 'Start game');
      expect(find.text('Meera'), findsOneWidget);
      expect(find.text('Your turn'), findsOneWidget);
      await tapText(tester, 'Throw Cowries');
      expect(store.game!.lastThrow, isNotNull);
      final saved = store.game!.toJson();
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Table preferences'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(store.game!.toJson(), saved);
      await tester.tap(find.byTooltip('Pause'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Main Menu');
      expect(find.text('Leave Game?'), findsOneWidget);
      await tapText(tester, 'Cancel');
      expect(store.game!.toJson(), saved);
      expect(find.text('Game table'), findsOneWidget);
      await tester.tap(find.byTooltip('Pause'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Main Menu');
      await tapText(tester, 'Leave Game');
      expect(store.game, isNull);
      expect(find.text('Continue game'), findsNothing);
      expect(find.text('Play Now'), findsOneWidget);
      final reloaded = TableStore();
      await reloaded.load();
      expect(reloaded.game, isNull);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'plays pending exact finish, celebrates, and restarts the same seats',
    (tester) async {
      final base = GameState.start(['Maya', 'Dev']);
      final near = GameState(
        players: [
          base.players[0].withPositions({0: 23, 1: 24, 2: 24, 3: 24}),
          base.players[1],
        ],
      );
      final pending = GameRules.throwShells(near, ShellThrow(1));
      final store = await launch(tester, const Size(1100, 820), game: pending);
      expect(find.byType(ActionChip), findsNothing);
      final token = find.byKey(const ValueKey('piece-0-0'));
      await tester.ensureVisible(token);
      await tester.tap(token);
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 170));
      }
      await tester.pumpAndSettle();
      expect(find.text('WINNER'), findsOneWidget);
      expect(find.text('Maya'), findsOneWidget);
      await tapText(tester, 'Play again');
      expect(store.game!.turn, 1);
      expect(store.game!.current.name, 'Maya');
      expect(
        store.game!.players.every((p) => p.tokens.every((t) => t.atHome)),
        true,
      );
      expect(tester.takeException(), isNull);
    },
  );
}
