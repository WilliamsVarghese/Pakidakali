import 'dart:convert';

import 'package:chowka_bara/game_logic/game_rules.dart';
import 'package:chowka_bara/game_logic/shell_throw.dart';
import 'package:chowka_bara/main.dart';
import 'package:chowka_bara/models/game_state.dart';
import 'package:chowka_bara/services/table_store.dart';
import 'package:flutter_test/flutter_test.dart';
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
        if (game != null) 'match.v1': jsonEncode(game.toJson()),
      });
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  final store = TableStore();
  await tester.pumpWidget(ChowkaBaraApp(store: store));
  await tester.pump(const Duration(milliseconds: 1200));
  await tester.pumpAndSettle();
  return store;
}

Future<void> tapText(WidgetTester tester, String label) async {
  final target = find.text(label).last;
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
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
    await tapText(tester, 'Play game');
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller!.text,
      'Riya',
    );
  });
  testWidgets(
    'phone starts a named three-player game and resumes after pausing',
    (tester) async {
      final store = await launch(tester, const Size(360, 780));
      await tapText(tester, 'Play game');
      await tapText(tester, '3');
      expect(find.byType(TextField), findsNWidgets(3));
      await tester.enterText(find.byType(TextField).first, 'Meera');
      await tapText(tester, 'Start game');
      expect(find.text('Meera’s turn'), findsOneWidget);
      await tapText(tester, 'Throw shells');
      expect(store.game!.lastThrow, isNotNull);
      final saved = store.game!.toJson();
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Table preferences'), findsOneWidget);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(store.game!.toJson(), saved);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      await tapText(tester, 'Return to home');
      await tapText(tester, 'Continue game');
      expect(store.game!.toJson(), saved);
      final reloaded = TableStore();
      await reloaded.load();
      expect(reloaded.game!.toJson(), saved);
      expect(tester.takeException(), isNull);
    },
  );
  testWidgets(
    'restores pending exact finish, celebrates, and restarts the same seats',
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
      await tapText(tester, 'Continue game');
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
