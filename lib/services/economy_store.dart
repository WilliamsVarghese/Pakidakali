import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/board_style.dart';
import '../models/completed_match.dart';
import '../models/game_state.dart';
import '../models/wallet.dart';
import 'wallet_lock.dart';

enum ShopOutcome {
  success,
  alreadyOwned,
  insufficient,
  locked,
  claimed,
  unavailable,
}

class _Account {
  Wallet wallet;
  CompletedMatch? result;
  _Account(this.wallet, this.result);
  String encode() =>
      jsonEncode({'wallet': wallet.toJson(), 'result': result?.toJson()});
}

/// Commit the wallet and latest result together, publishing changes only after storage succeeds.
class EconomyStore extends ChangeNotifier {
  static const _key = 'pakida.account.v1';
  static Future<void>? _queue;
  final preferences = SharedPreferencesAsync();
  Wallet wallet = Wallet();
  CompletedMatch? lastResult;
  bool economyUnavailable = false;

  Future<ShopOutcome> _change(
    ShopOutcome Function(_Account) apply, {
    bool migrate = false,
  }) async {
    var outcome = ShopOutcome.unavailable;
    final work = (_queue ?? Future<void>.value()).then(
      (_) => withWalletLock(() async {
        final raw = await preferences.getString(_key);
        final data = raw == null ? null : jsonDecode(raw) as Map;
        final account = _Account(
          data == null ? Wallet() : Wallet.fromJson(data['wallet'] as Map),
          data?['result'] == null
              ? null
              : CompletedMatch.fromJson(data!['result'] as Map),
        );
        if (migrate && account.result == null) {
          for (final key in ['result.v1', 'match.v1']) {
            final legacy = await preferences.getString(key);
            if (legacy == null) continue;
            try {
              final finished = GameState.fromJson(
                jsonDecode(legacy) as Map<String, dynamic>,
              );
              if (finished.won) {
                account.result = CompletedMatch.fromGame(
                  finished,
                  legacy: true,
                );
                break;
              }
            } on FormatException {
              continue;
            } on TypeError {
              continue;
            } on ArgumentError {
              continue;
            }
          }
        }
        if (!account.wallet.initialBonusClaimed) {
          account.wallet = account.wallet.copyWith(
            balance: account.wallet.balance + Wallet.startingCoins,
            initialBonusClaimed: true,
          );
        }
        final action = apply(account);
        final encoded = account.encode();
        if (encoded != raw) await preferences.setString(_key, encoded);
        wallet = account.wallet;
        lastResult = account.result;
        if (migrate) {
          await preferences.remove('match.v1');
          await preferences.remove('result.v1');
        }
        outcome = action;
        economyUnavailable = false;
      }),
    );
    final current = _queue = work.catchError((Object error) {
      economyUnavailable = true;
    });
    await current;
    if (identical(_queue, current)) _queue = null;
    notifyListeners();
    return outcome;
  }

  Future<ShopOutcome> refreshEconomy() => _change((_) => ShopOutcome.success);

  Future<ShopOutcome> loadEconomy() =>
      _change((_) => ShopOutcome.success, migrate: true);

  Future<ShopOutcome> buy(BoardStyle board) => _change((account) {
    final w = account.wallet;
    if (w.owned.contains(board)) return ShopOutcome.alreadyOwned;
    if (w.balance < board.price) return ShopOutcome.insufficient;
    account.wallet = w.copyWith(
      balance: w.balance - board.price,
      owned: {...w.owned, board},
    );
    return ShopOutcome.success;
  });

  Future<ShopOutcome> equip(BoardStyle board) => _change((account) {
    if (!account.wallet.owned.contains(board)) return ShopOutcome.locked;
    account.wallet = account.wallet.copyWith(equipped: board);
    return ShopOutcome.success;
  });

  Future<ShopOutcome> claimDaily({DateTime? now}) => _change((account) {
    final date = now ?? DateTime.now();
    final w = account.wallet;
    if (!w.canClaim(date)) return ShopOutcome.claimed;
    account.wallet = w.copyWith(
      balance: w.balance + Wallet.dailyCoins,
      lastClaim: Wallet.day(date),
    );
    return ShopOutcome.success;
  });

  @protected
  Future<ShopOutcome> recordVictory(CompletedMatch receipt) =>
      _change((account) {
        account.wallet = account.wallet.copyWith(
          balance: account.wallet.balance + receipt.earned,
        );
        account.result = receipt;
        return ShopOutcome.success;
      });
}
