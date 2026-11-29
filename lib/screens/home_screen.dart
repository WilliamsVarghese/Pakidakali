import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/table_store.dart';
import '../utils/style.dart';
import '../widgets/chrome.dart';
import '../widgets/ornament.dart';

class HomeScreen extends StatelessWidget {
  final TableStore store;
  const HomeScreen(this.store, {super.key});

  Future<void> _exit(BuildContext context) async {
    if (!await confirmAction(
          context,
          'Leave the table?',
          'Your current game is saved on this device.',
          'Exit game',
        ) ||
        !context.mounted) {
      return;
    }
    store.foreground(false);
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      await SystemNavigator.pop();
    } else {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: Text('Table closed', style: TableStyle.title(29)),
          content: const Text(
            'You can close this tab or return to the game room.',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Return to game room'),
            ),
          ],
        ),
      );
      store.foreground(true);
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) {
      return Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) {
              final narrow = box.maxWidth < 720;
              final pad = box.maxWidth < 480 ? 16.0 : 32.0;
              return SingleChildScrollView(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1190),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: pad),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: narrow ? 14 : 23,
                            ),
                            child: Row(
                              children: [
                                const Expanded(
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Brand(),
                                    ),
                                  ),
                                ),
                                RoundAction(
                                  store.sound
                                      ? Icons.volume_up_outlined
                                      : Icons.volume_off_outlined,
                                  store.sound ? 'Mute sound' : 'Enable sound',
                                  () => store.settings(newSound: !store.sound),
                                ),
                                const SizedBox(width: 8),
                                RoundAction(
                                  Icons.logout_rounded,
                                  'Exit game',
                                  () => _exit(context),
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 1, color: TableStyle.line),
                          SizedBox(height: narrow ? 22 : 31),
                          Row(
                            children: [
                              Container(
                                width: 23,
                                height: 2,
                                color: const Color(0xff9f7c46),
                              ),
                              const SizedBox(width: 10),
                              Text('GAME ROOM', style: TableStyle.label()),
                            ],
                          ),
                          const SizedBox(height: 14),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(
                              narrow ? 20 : 26,
                            ),
                            child: ColoredBox(
                              color: TableStyle.deep,
                              child: narrow
                                  ? Column(
                                      children: [
                                        AspectRatio(
                                          aspectRatio: 1.55,
                                          child: _HeroArt(narrow: true),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            24,
                                            12,
                                            24,
                                            25,
                                          ),
                                          child: _HeroCopy(store, narrow: true),
                                        ),
                                      ],
                                    )
                                  : IntrinsicHeight(
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          Expanded(
                                            flex: 10,
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                    43,
                                                    43,
                                                    10,
                                                    43,
                                                  ),
                                              child: _HeroCopy(
                                                store,
                                                narrow: false,
                                              ),
                                            ),
                                          ),
                                          const Expanded(
                                            flex: 11,
                                            child: _HeroArt(narrow: false),
                                          ),
                                        ],
                                      ),
                                    ),
                            ),
                          ),
                          SizedBox(height: narrow ? 15 : 22),
                          LayoutBuilder(
                            builder: (context, area) {
                              final cards = [
                                _MenuCard(
                                  icon: Icons.menu_book_rounded,
                                  title: 'How to play',
                                  detail: 'Shells, safe squares & captures',
                                  onTap: () =>
                                      Navigator.pushNamed(context, '/rules'),
                                ),
                                _MenuCard(
                                  icon: Icons.tune_rounded,
                                  title: 'Settings',
                                  detail: 'Sound, music & table preferences',
                                  onTap: () =>
                                      Navigator.pushNamed(context, '/settings'),
                                ),
                              ];
                              return area.maxWidth < 620
                                  ? Column(
                                      children: [
                                        cards[0],
                                        const SizedBox(height: 10),
                                        cards[1],
                                      ],
                                    )
                                  : Row(
                                      children: [
                                        Expanded(child: cards[0]),
                                        const SizedBox(width: 16),
                                        Expanded(child: cards[1]),
                                      ],
                                    );
                            },
                          ),
                          if (store.saveFailed)
                            const Padding(
                              padding: EdgeInsets.only(top: 12),
                              child: Text(
                                'Device storage is unavailable. This session may not be saved.',
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 23),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.offline_pin_outlined,
                                  size: 15,
                                  color: TableStyle.muted,
                                ),
                                const SizedBox(width: 7),
                                Text(
                                  'Offline play',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: TableStyle.muted,
                                  ),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 10),
                                  child: Text('·'),
                                ),
                                const Text(
                                  'One device',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: TableStyle.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      );
    },
  );
}

class _HeroArt extends StatelessWidget {
  final bool narrow;
  const _HeroArt({required this.narrow});
  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      Image.asset(
        'assets/art/table.png',
        fit: BoxFit.cover,
        alignment: const Alignment(0, .1),
        semanticLabel: 'Polished wooden Chowka Bara board with brass inlay and cowrie shells',
      ),
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: narrow ? Alignment.bottomCenter : Alignment.centerLeft,
            end: narrow ? Alignment.topCenter : Alignment.centerRight,
            colors: const [TableStyle.deep, Color(0x00102f29)],
            stops: [0, narrow ? 0.18 : .19],
          ),
        ),
      ),
    ],
  );
}

class _HeroCopy extends StatelessWidget {
  final TableStore store;
  final bool narrow;
  const _HeroCopy(this.store, {required this.narrow});
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const Rosette(size: 18),
          const SizedBox(width: 9),
          Flexible(
            child: Text(
              'TRADITIONAL INDIAN BOARD GAME',
              style: TableStyle.label(TableStyle.gold)
                  .copyWith(fontSize: narrow ? 9 : 10, letterSpacing: 1.45),
            ),
          ),
        ],
      ),
      SizedBox(height: narrow ? 8 : 17),
      Text(
        narrow ? 'Chowka Bara' : 'Chowka\nBara',
        style: TableStyle.title(
          narrow ? 46 : 77,
          const Color(0xfffff6df),
        ).copyWith(height: .97),
      ),
      SizedBox(height: narrow ? 8 : 16),
      const Text(
        'Cast the cowries and race your four tokens to the lotus.',
        style: TextStyle(color: Color(0xffd6dfcf), fontSize: 16, height: 1.45),
      ),
      SizedBox(height: narrow ? 13 : 20),
      Wrap(
        spacing: 18,
        runSpacing: 6,
        children: [
          for (final item in [
            (Icons.people_outline, '2–4 players'),
            (Icons.sync_alt_rounded, 'Pass & play'),
          ])
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(item.$1, size: 17, color: TableStyle.gold),
                const SizedBox(width: 7),
                Text(
                  item.$2,
                  style: const TextStyle(
                    color: Color(0xffe3e7db),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
        ],
      ),
      SizedBox(height: narrow ? 17 : 25),
      Wrap(
        spacing: 8,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          TableButton(
            'Play game',
            Icons.play_arrow_rounded,
            () => Navigator.pushNamed(context, '/setup'),
            gold: true,
          ),
          TextButton.icon(
            onPressed: store.game == null
                ? null
                : () {
                    if (store.game!.won) {
                      Navigator.pushNamed(context, '/winner');
                    } else {
                      openGame(context);
                    }
                  },
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              disabledForegroundColor: const Color(0xff9baaa1),
              minimumSize: const Size(90, 48),
            ),
            icon: const Icon(Icons.history_rounded, size: 18),
            label: Text(
              store.game?.won == true ? 'View result' : 'Continue game',
            ),
          ),
        ],
      ),
    ],
  );
}

class _MenuCard extends StatelessWidget {
  final IconData icon;
  final String title, detail;
  final VoidCallback onTap;
  const _MenuCard({
    required this.icon,
    required this.title,
    required this.detail,
    required this.onTap,
  });
  @override
  Widget build(BuildContext context) => Material(
    color: TableStyle.card,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: const BorderSide(color: TableStyle.line),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xffe9ecdf),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: TableStyle.forest, size: 23),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TableStyle.title(24)),
                  const SizedBox(height: 4),
                  Text(
                    detail,
                    style: const TextStyle(
                      color: TableStyle.muted,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: TableStyle.muted,
              size: 20,
            ),
          ],
        ),
      ),
    ),
  );
}
