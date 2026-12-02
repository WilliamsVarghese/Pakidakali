import 'board_style.dart';

class Wallet {
  static const startingCoins = 500, dailyCoins = 50;
  final int balance;
  final Set<BoardStyle> owned;
  final BoardStyle equipped;
  final String? lastClaim;
  final bool initialBonusClaimed;

  Wallet({
    this.balance = 0,
    Set<BoardStyle> owned = const {BoardStyle.classic},
    this.equipped = BoardStyle.classic,
    this.lastClaim,
    this.initialBonusClaimed = false,
  }) : owned = Set.unmodifiable(owned);

  Wallet copyWith({
    int? balance,
    Set<BoardStyle>? owned,
    BoardStyle? equipped,
    String? lastClaim,
    bool? initialBonusClaimed,
  }) => Wallet(
    balance: balance ?? this.balance,
    owned: owned ?? this.owned,
    equipped: equipped ?? this.equipped,
    lastClaim: lastClaim ?? this.lastClaim,
    initialBonusClaimed: initialBonusClaimed ?? this.initialBonusClaimed,
  );

  Map<String, dynamic> toJson() => {
    'balance': balance,
    'owned': owned.map((s) => s.id).toList(),
    'equipped': equipped.id,
    'lastClaim': lastClaim,
    'initialBonusClaimed': initialBonusClaimed,
  };

  factory Wallet.fromJson(Map data) {
    final owned = {
      BoardStyle.classic,
      ...(data['owned'] as List).map(BoardStyle.byId).whereType<BoardStyle>(),
    };
    final equipped = BoardStyle.byId(data['equipped']);
    final balance = data['balance'] as int;
    if (balance < 0) throw const FormatException('Negative coin balance');
    return Wallet(
      balance: balance,
      owned: owned,
      equipped: equipped != null && owned.contains(equipped)
          ? equipped
          : BoardStyle.classic,
      lastClaim: data['lastClaim'] as String?,
      initialBonusClaimed: data['initialBonusClaimed'] as bool,
    );
  }

  static String day(DateTime date) =>
      date.toLocal().toIso8601String().substring(0, 10);
  bool canClaim(DateTime now) =>
      lastClaim == null || day(now).compareTo(lastClaim!) > 0;
}
