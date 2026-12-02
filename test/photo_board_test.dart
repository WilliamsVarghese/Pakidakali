import 'package:chowka_bara/game_logic/game_rules.dart';
import 'package:chowka_bara/game_logic/shell_throw.dart';
import 'package:chowka_bara/models/game_state.dart';
import 'package:chowka_bara/models/board_style.dart';
import 'package:chowka_bara/widgets/wooden_board.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  for (final style in BoardStyle.values) {
    for (final side in [310.0, 520.0]) {
      testWidgets('board taps follow ${style.title} grid at width $side', (
        tester,
      ) async {
        final base = GameState.start(['Maya', 'Dev']);
        final game = GameRules.throwShells(
          GameState(
            players: [
              base.players[0].withPositions({0: 13}),
              base.players[1],
            ],
          ),
          ShellThrow(1),
        );
        final selections = <int>[];
        await tester.pumpWidget(
          MaterialApp(
            home: Center(
              child: SizedBox(
                width: side,
                child: WoodenBoard(
                  style: style,
                  game: game,
                  onToken: selections.add,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final origin = tester.getTopLeft(find.byType(WoodenBoard));
        Future<void> tapTable(double x, double y) =>
            tester.tapAt(origin + Offset(x, y) * side);

        // The bottom-left destination spans x=.116 to .2696 and y=.7304 to .884.
        // Its left and bottom borders are horizontal/vertical across this cell.
        await tapTable(.112, .83);
        await tapTable(.18, .89);
        expect(selections, isEmpty);
        await tapTable(.121, .878);
        expect(selections, [0]);

        // A 1 can also enter a counter. Select the third southern reserve,
        // followed by the crossed square in the center of the bottom row.
        await tapTable(.543, .962);
        await tapTable(.50, .807);
        expect(selections, [0, 2, 1]);
      });
    }
  }
}
