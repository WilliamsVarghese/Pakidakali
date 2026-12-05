import 'package:material_ui/material_ui.dart';

import '../models/board_style.dart';
import '../services/economy_store.dart';
import '../services/table_store.dart';
import '../utils/style.dart';
import '../widgets/chrome.dart';
import '../widgets/heritage.dart';
import '../widgets/pakida_coin.dart';
import '../widgets/themed_board.dart';

class ShopScreen extends StatelessWidget {
  final TableStore store;
  const ShopScreen(this.store, {super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => PageShell(
      title: 'Board Shop',
      onForest: true,
      width: 840,
      section: ModalRoute.of(context)?.settings.arguments == 'settings'
          ? null
          : '/shop',
      action: CoinBalance(store.wallet.balance),
      child: LayoutBuilder(
        builder: (context, box) {
          final columns = box.maxWidth >= 1000
              ? 4
              : box.maxWidth >= 650
              ? 3
              : 2;
          const gap = 12.0;
          final width = (box.maxWidth - gap * (columns - 1)) / columns;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                decoration: TableStyle.panel(lit: true),
                padding: const EdgeInsets.fromLTRB(10, 6, 15, 6),
                child: Row(
                  children: [
                    SizedBox.square(
                      dimension: box.maxWidth < 500 ? 90 : 135,
                      child: ThemedBoard(store.wallet.equipped),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'EQUIPPED BOARD',
                            style: TableStyle.label(TableStyle.gold),
                          ),
                          Text(
                            store.wallet.equipped.title,
                            style: TableStyle.title(24),
                          ),
                          Text(
                            '${store.wallet.owned.length} of ${BoardStyle.values.length} owned',
                            style: const TextStyle(color: TableStyle.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              const SectionHeading('BOARD COLLECTION'),
              const SizedBox(height: 10),
              Wrap(
                spacing: gap,
                runSpacing: 16,
                children: [
                  for (final board in BoardStyle.values)
                    SizedBox(
                      width: width,
                      child: _BoardCard(store, board, key: ValueKey(board.id)),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _BoardCard extends StatefulWidget {
  final TableStore store;
  final BoardStyle board;
  const _BoardCard(this.store, this.board, {super.key});
  @override
  State<_BoardCard> createState() => _BoardCardState();
}

class _BoardCardState extends State<_BoardCard> {
  BoardStyle get board => widget.board;
  bool get owned => widget.store.wallet.owned.contains(board);
  bool get equipped => widget.store.wallet.equipped == board;
  bool busy = false;

  void _message(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _act() async {
    if (busy || equipped) return;
    setState(() => busy = true);
    try {
      if (owned) {
        final result = await widget.store.equip(board);
        if (mounted) {
          _message(
            result == ShopOutcome.success
                ? '${board.title} equipped.'
                : 'Could not equip this board. Try again.',
          );
        }
        return;
      }
      final accepted = await confirmAction(
        context,
        'Unlock ${board.title}?',
        'Spend ${board.price} Pakida Coins to own this board permanently.',
        'Buy board',
      );
      if (!mounted || !accepted) return;
      final result = await widget.store.buy(board);
      if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
      switch (result) {
        case ShopOutcome.success:
          final equipNow = await confirmAction(
            context,
            '${board.title} unlocked',
            'Use this board for your next game?',
            'Equip now',
            artwork: SizedBox.square(dimension: 110, child: ThemedBoard(board)),
          );
          if (equipNow && mounted) {
            final outcome = await widget.store.equip(board);
            if (mounted && outcome != ShopOutcome.success) {
              _message('Could not equip this board. Try again.');
            }
          }
        case ShopOutcome.insufficient:
          _message(
            'You need ${board.price - widget.store.wallet.balance} more Pakida Coins.',
          );
        case ShopOutcome.alreadyOwned:
          _message('You already own this board.');
        default:
          _message('Purchase could not be saved. Try again.');
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _preview() async {
    final action = await showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: TableStyle.deep,
        insetPadding: const EdgeInsets.all(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        board.title,
                        style: TableStyle.title(29, TableStyle.onForest),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Close preview',
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close, color: TableStyle.onForest),
                    ),
                  ],
                ),
                AspectRatio(aspectRatio: 1, child: ThemedBoard(board)),
                Text(
                  board.description,
                  style: const TextStyle(color: TableStyle.mutedOnForest),
                ),
                if (!equipped)
                  Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: TableButton(
                      owned ? 'Equip board' : 'Buy · ${board.price}',
                      owned ? Icons.check : Icons.shopping_bag_outlined,
                      () => Navigator.pop(ctx, true),
                      gold: true,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (action == true && mounted) await _act();
  }

  @override
  Widget build(BuildContext context) {
    final status = board == BoardStyle.classic
        ? 'Free'
        : owned
        ? 'Owned'
        : 'Locked';
    return AnimatedContainer(
      duration: TableStyle.motion(context),
      decoration: BoxDecoration(
        color: TableStyle.deep,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: equipped ? TableStyle.gold : const Color(0xff4b6456),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            button: true,
            label: 'Preview ${board.title}',
            excludeSemantics: true,
            child: InkWell(
              onTap: _preview,
              child: AspectRatio(
                aspectRatio: 1,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(7),
                      child: Transform.scale(
                        scale: 1.12,
                        child: ThemedBoard(board),
                      ),
                    ),
                    const IgnorePointer(
                      child: CustomPaint(painter: BrassCorners()),
                    ),
                    const Positioned(
                      right: 6,
                      top: 5,
                      child: Icon(
                        Icons.open_in_full,
                        size: 14,
                        color: TableStyle.gold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(11, 0, 11, 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  board.title,
                  style: TableStyle.title(21, TableStyle.onForest),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Icon(
                      owned ? Icons.check_circle_outline : Icons.lock_outline,
                      size: 14,
                      color: TableStyle.gold,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        status,
                        style: const TextStyle(
                          color: TableStyle.mutedOnForest,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: equipped || busy ? null : _act,
                    style: FilledButton.styleFrom(
                      backgroundColor: owned
                          ? TableStyle.forest
                          : TableStyle.gold,
                      foregroundColor: owned
                          ? TableStyle.onForest
                          : TableStyle.deep,
                      disabledForegroundColor: TableStyle.mutedOnForest,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: owned
                        ? Text(equipped ? 'Equipped' : 'Equip')
                        : Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 4,
                            children: [
                              const Text('Buy'),
                              const PakidaCoin(size: 16),
                              Text('${board.price}'),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
