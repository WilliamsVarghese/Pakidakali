import 'package:chowka_bara/game_logic/game_rules.dart';
import 'package:chowka_bara/game_logic/shell_throw.dart';
import 'package:chowka_bara/models/game_state.dart';
import 'package:chowka_bara/widgets/wooden_board.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'widget_test.dart' show launch, tapText;

void main() {
  for (final size in const [
    Size(360, 800),
    Size(393, 852),
    Size(412, 915),
    Size(768, 1024),
  ]) {
    testWidgets(
      'dashboard, four tabs and live seats at ${size.width} × ${size.height}',
      (tester) async {
        final store = await launch(tester, size);
        expect(find.text('പകിടകളി'), findsOneWidget);
        await tapText(tester, 'Claim');
        expect(store.wallet.balance, 550);
        expect(find.text('Claimed'), findsOneWidget);
        await tapText(tester, 'Shop');
        expect(find.text('BOARD COLLECTION'), findsOneWidget);
        await tapText(tester, 'Statistics');
        expect(find.text('No completed match'), findsOneWidget);
        await tapText(tester, 'Profile');
        expect(find.text('Display name'), findsOneWidget);
        await tapText(tester, 'Home');
        await tapText(tester, 'Player vs Computer');
        await tapText(tester, '3');
        await tapText(tester, 'Hard');
        await tapText(tester, 'Start game');
        expect(find.text('0/4 finished'), findsNWidgets(4));
        expect(find.text('Throw Cowries'), findsOneWidget);
        expect(find.byType(WoodenBoard), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );
  }
  testWidgets(
    'Baara result prompts a move before offering an actual bonus throw',
    (tester) async {
      final pending = GameRules.throwShells(
        GameState.start(['Anu', 'Dev']),
        ShellThrow(0),
      );
      final store = await launch(tester, const Size(393, 852), game: pending);
      expect(find.text('Baara · 8'), findsOneWidget);
      expect(find.text('Throw Cowries'), findsNothing);
      expect(find.text('Tap a lit token or gold square.'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('piece-0-0')));
      for (var i = 0; i < 8; i++) {
        await tester.pump(const Duration(milliseconds: 150));
      }
      await tester.pumpAndSettle();
      expect(store.game!.active, 0);
      expect(find.text('Bonus throw · Go again'), findsOneWidget);
      expect(find.text('Throw Cowries'), findsOneWidget);
    },
  );
}
