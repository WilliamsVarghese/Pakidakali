import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../services/table_store.dart';
import '../utils/style.dart';
import '../widgets/chrome.dart';
import '../widgets/counter_disc.dart';
import '../widgets/heritage.dart';
import '../widgets/pakida_coin.dart';
import '../widgets/table_backdrop.dart';
import '../widgets/themed_board.dart';
import '../models/board_style.dart';

class HomeScreen extends StatelessWidget {
  final TableStore store;
  const HomeScreen(this.store, {super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => Scaffold(
      backgroundColor: TableStyle.deep,
      bottomNavigationBar: const HeritageNav('/home'),
      body: Stack(
        fit: StackFit.expand,
        children: [
          const TableBackdrop(),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 780),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 9, 10, 9),
                      child: Row(
                        children: [
                          Tooltip(
                            message: 'Player profile',
                            child: InkWell(
                              onTap: () =>
                                  Navigator.pushNamed(context, '/profile'),
                              child: const Medallion(
                                Icons.person_outline_rounded,
                                size: 42,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'PLAYER PROFILE',
                                  style: TableStyle.label(TableStyle.gold)
                                      .copyWith(fontSize: 9),
                                ),
                                Text(
                                  store.profileName.isEmpty
                                      ? 'Guest player'
                                      : store.profileName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                    color: TableStyle.paper,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          CoinBalance(store.wallet.balance),
                          IconButton(
                            tooltip: 'Settings',
                            icon: const Icon(
                              Icons.settings_outlined,
                              color: TableStyle.gold,
                            ),
                            onPressed: () =>
                                Navigator.pushNamed(context, '/settings'),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1, color: TableStyle.line),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const _HeroTable(),
                            const SizedBox(height: 12),
                            const SectionHeading('GAME MODES'),
                            const SizedBox(height: 7),
                            const ModeCards(),
                            const SizedBox(height: 12),
                            DailyClaim(store),
                            const SizedBox(height: 12),
                            _ShopShelf(store.wallet.equipped),
                            if (store.lastResult != null)
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () =>
                                      Navigator.pushNamed(context, '/winner'),
                                  icon: const Icon(
                                    Icons.emoji_events_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('View result'),
                                ),
                              ),
                            if (store.saveFailed || store.economyUnavailable)
                              const Text(
                                'Device storage is unavailable. Preferences and results may be unavailable.',
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _HeroTable extends StatelessWidget {
  const _HeroTable();
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final height = (MediaQuery.sizeOf(context).height * .405).clamp(
        270.0,
        450.0,
      );
      return Container(
        height: height,
        decoration: TableStyle.panel(lit: true),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              'assets/art/table.png',
              fit: BoxFit.cover,
              alignment: const Alignment(0, .15),
              semanticLabel: 'Handcrafted Pakidakali board on green felt',
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xf1092119),
                    Color(0xa5092119),
                    Color(0x00092119),
                    Color(0x10092119),
                    Color(0xed092119),
                  ],
                  stops: [0, .19, .42, .67, 1],
                ),
              ),
            ),
            Positioned(
              top: 13,
              left: 16,
              right: 16,
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(
                        width: 24,
                        child: Divider(color: TableStyle.gold),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'പകിടകളി',
                        style: const TextStyle(
                          fontFamily: 'Noto Sans Malayalam',
                          fontSize: 17,
                          color: TableStyle.gold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const SizedBox(
                        width: 24,
                        child: Divider(color: TableStyle.gold),
                      ),
                    ],
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'PAKIDAKALI',
                      style:
                          TableStyle.title(
                            box.maxWidth > 530 ? 64 : 43,
                            TableStyle.paper,
                          ).copyWith(
                            letterSpacing: 1.7,
                            shadows: const [
                              Shadow(color: Colors.black, blurRadius: 12),
                            ],
                          ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              bottom: 61,
              right: 12,
              child: ExcludeSemantics(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: TableStyle.motion(context, 1500),
                  builder: (_, t, _) => Transform.translate(
                    offset: Offset(0, -4 * math.sin(t * math.pi)),
                    child: Transform.rotate(
                      angle: .18 * t,
                      child: const CounterDisc(size: 30, seat: 0),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 12,
              left: 30,
              right: 30,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 350),
                  child: SizedBox(
                    width: double.infinity,
                    child: TableButton(
                      'Play Now',
                      Icons.play_arrow_rounded,
                      () => Navigator.pushNamed(context, '/modes'),
                      gold: true,
                    ),
                  ),
                ),
              ),
            ),
            const IgnorePointer(child: CustomPaint(painter: BrassCorners())),
          ],
        ),
      );
    },
  );
}

class _ShopShelf extends StatelessWidget {
  final BoardStyle equipped;
  const _ShopShelf(this.equipped);
  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xff2e231b),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: const BorderSide(color: TableStyle.brass),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => Navigator.pushNamed(context, '/shop'),
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: Opacity(
                opacity: .30,
                child: Image.asset('assets/art/walnut.jpg', fit: BoxFit.cover),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Board Shop', style: TableStyle.title(23)),
                      const SizedBox(height: 3),
                      Text(
                        'Equipped · ${equipped.title}',
                        style: const TextStyle(
                          color: TableStyle.paper,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 83,
                  height: 68,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Positioned(
                        left: 3,
                        child: Transform.rotate(
                          angle: -.18,
                          child: const SizedBox.square(
                            dimension: 58,
                            child: ThemedBoard(BoardStyle.marble),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        child: Transform.rotate(
                          angle: .13,
                          child: SizedBox.square(
                            dimension: 62,
                            child: ThemedBoard(equipped),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: TableStyle.gold),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
