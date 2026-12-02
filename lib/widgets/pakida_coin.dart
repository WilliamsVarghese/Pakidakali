import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/wallet.dart';
import '../services/economy_store.dart';
import '../utils/style.dart';

class PakidaCoin extends StatelessWidget {
  final double size;
  const PakidaCoin({super.key, this.size = 22});
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xfff7dd99), width: 1),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xffffebb2),
            Color(0xffe0ad4e),
            Color(0xffa76f26),
            Color(0xffffdd83),
          ],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x553a2107),
            offset: Offset(0, 1),
            blurRadius: 2,
          ),
        ],
      ),
      child: Container(
        width: size * .77,
        height: size * .77,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xaa946728)),
        ),
        child: Text(
          'P',
          textScaler: TextScaler.noScaling,
          style: TableStyle.title(size * .58, const Color(0xff69451c)),
        ),
      ),
    ),
  );
}

class CoinBalance extends StatelessWidget {
  final int balance;
  const CoinBalance(this.balance, {super.key});
  @override
  Widget build(BuildContext context) => Semantics(
    label: '$balance Pakida Coins',
    excludeSemantics: true,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xff193a2f),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xff937b4c)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const PakidaCoin(size: 20),
            const SizedBox(width: 6),
            Text(
              '$balance',
              style: const TextStyle(
                color: TableStyle.onForest,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class DailyClaim extends StatefulWidget {
  final EconomyStore store;
  const DailyClaim(this.store, {super.key});
  @override
  State<DailyClaim> createState() => _DailyClaimState();
}

class _DailyClaimState extends State<DailyClaim> with WidgetsBindingObserver {
  Timer? midnight;
  bool working = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _schedule();
  }

  void _schedule() {
    midnight?.cancel();
    final now = DateTime.now(),
        next = DateTime(now.year, now.month, now.day + 1);
    midnight = Timer(next.difference(now), _refresh);
  }

  void _refresh() {
    if (mounted) {
      setState(() {});
      _schedule();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  @override
  void dispose() {
    midnight?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final available = widget.store.wallet.canClaim(DateTime.now());
    return TextButton.icon(
      style: TextButton.styleFrom(
        foregroundColor: TableStyle.gold,
        disabledForegroundColor: TableStyle.mutedOnForest,
      ),
      icon: Icon(
        available ? Icons.card_giftcard : Icons.check_circle_outline,
        size: 18,
      ),
      label: Text(
        available
            ? 'Claim daily gift · +${Wallet.dailyCoins}'
            : 'Daily gift claimed',
      ),
      onPressed: working || !available
          ? null
          : () async {
              setState(() => working = true);
              final result = await widget.store.claimDaily();
              if (!context.mounted) return;
              setState(() => working = false);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(switch (result) {
                    ShopOutcome.success => '50 Pakida Coins added.',
                    ShopOutcome.claimed => 'Today’s gift is already claimed.',
                    _ => 'Could not save the daily gift. Try again.',
                  }),
                ),
              );
            },
    );
  }
}
