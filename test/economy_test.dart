import 'dart:convert';

import 'package:chowka_bara/game_logic/game_rules.dart';
import 'package:chowka_bara/game_logic/shell_throw.dart';
import 'package:chowka_bara/models/board_style.dart';
import 'package:chowka_bara/models/game_state.dart';
import 'package:chowka_bara/models/match_stats.dart';
import 'package:chowka_bara/services/economy_store.dart';
import 'package:chowka_bara/services/table_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

GameState finish({
  bool ai = true,
  int winner = 0,
  Difficulty level = Difficulty.medium,
}) {
  final base = GameState.start(
    ['Meera', 'Ravi'],
    vsComputer: ai,
    difficulty: level,
  );
  final near = GameState(
    players: [
      for (var i = 0; i < 2; i++)
        i == winner
            ? base.players[i].withPositions({0: 23, 1: 24, 2: 24, 3: 24})
            : base.players[i],
    ],
    active: winner,
    stats: base.stats,
    difficulty: level,
  );
  return GameRules.move(GameRules.throwShells(near, ShellThrow(1)), 0).state;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(
    () => SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.withData({}),
  );
  test('welcome coins are issued once even with concurrent opens', () async {
    final first = TableStore(), second = TableStore();
    await Future.wait([first.load(), second.load(), first.load()]);
    expect(second.wallet.balance, 500);
    expect(first.wallet.initialBonusClaimed, isTrue);
    expect(first.wallet.owned, {BoardStyle.classic});
  });
  test(
    'daily gift follows the local calendar across reload and midnight',
    () async {
      final a = TableStore(), b = TableStore();
      await a.load();
      final before = DateTime(2026, 12, 2, 23, 59);
      final claims = await Future.wait([
        a.claimDaily(now: before),
        b.claimDaily(now: before),
      ]);
      expect(claims, containsAll([ShopOutcome.claimed, ShopOutcome.success]));
      await b.load();
      expect(b.wallet.balance, 550);
      expect(
        await b.claimDaily(now: DateTime(2026, 12, 1)),
        ShopOutcome.claimed,
      );
      expect(
        await b.claimDaily(now: DateTime(2026, 12, 3)),
        ShopOutcome.success,
      );
      expect(b.wallet.balance, 600);
    },
  );
  test(
    'purchases, insufficient funds, double taps, equip and persistence',
    () async {
      final a = TableStore(), b = TableStore();
      await a.load();
      expect(await a.equip(BoardStyle.galaxy), ShopOutcome.locked);
      expect(await a.buy(BoardStyle.galaxy), ShopOutcome.insufficient);
      final results = await Future.wait([
        a.buy(BoardStyle.walnut),
        b.buy(BoardStyle.walnut),
      ]);
      expect(
        results,
        containsAll([ShopOutcome.success, ShopOutcome.alreadyOwned]),
      );
      expect(await a.buy(BoardStyle.marble), ShopOutcome.insufficient);
      await b.equip(BoardStyle.walnut);
      await a.load();
      expect(a.wallet.balance, 250);
      expect(a.wallet.equipped, BoardStyle.walnut);
      await a.equip(BoardStyle.classic);
      await a.equip(BoardStyle.walnut);
      expect(a.wallet.balance, 250);
      expect(a.wallet.owned, {BoardStyle.classic, BoardStyle.walnut});
    },
  );
  for (final level in Difficulty.values) {
    for (final winner in [0, 1]) {
      test(
        '${level.name} AI match pays the human once, winner seat $winner',
        () async {
          final store = TableStore();
          await store.load();
          final won = finish(level: level, winner: winner);
          store.updateGame(won);
          final paid = winner == 1 ? 10 : [25, 50, 100][level.index];
          final results = await Future.wait([
            store.completeGame(won),
            store.completeGame(won),
          ]);
          expect(results, containsAll([true, false]));
          expect(await store.completeGame(won), isFalse);
          expect(store.wallet.balance, 500 + paid);
          expect(store.lastResult!.earned, paid);
          final reopened = TableStore();
          await reopened.load();
          expect(reopened.wallet.balance, 500 + paid);
          expect(reopened.lastResult!.earned, paid);
          expect(reopened.game, isNull);
          final raw = (await SharedPreferencesAsync().getString(
            'pakida.account.v1',
          ))!;
          expect(
            jsonDecode(raw)['wallet'].keys,
            unorderedEquals([
              'balance',
              'owned',
              'equipped',
              'lastClaim',
              'initialBonusClaimed',
            ]),
          );
          for (final key in ['positions', 'mask', 'choosing']) {
            expect(raw, isNot(contains('"$key"')));
          }
        },
      );
    }
  }
  test('local completion and abandoned AI matches pay zero', () async {
    final store = TableStore();
    await store.load();
    final local = finish(ai: false);
    store.updateGame(local);
    expect(await store.completeGame(local), isTrue);
    expect(store.lastResult!.earned, 0);
    final abandoned = finish();
    store.updateGame(abandoned);
    store.discardGame();
    expect(await store.completeGame(abandoned), isFalse);
    final reopened = TableStore();
    await reopened.load();
    expect(reopened.wallet.balance, 500);
    expect(reopened.game, isNull);
  });
}
