import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/table_store.dart';
import '../utils/style.dart';
import '../widgets/chrome.dart';
import '../widgets/pakida_coin.dart';
import '../widgets/ornament.dart';

class HomeScreen extends StatelessWidget {
  final TableStore store;
  const HomeScreen(this.store, {super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: TableStyle.deep,
      ),
      child: Scaffold(
        backgroundColor: TableStyle.deep,
        body: SafeArea(
          child: Column(
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1190),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        RoundAction(
                          Icons.person_outline_rounded,
                          'Player profile',
                          () => Navigator.pushNamed(context, '/profile'),
                          onForest: true,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            store.profileName.isEmpty
                                ? 'Player profile'
                                : store.profileName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TableStyle.title(24, TableStyle.onForest),
                          ),
                        ),
                        CoinBalance(store.wallet.balance),
                        const SizedBox(width: 6),
                        RoundAction(
                          Icons.settings_outlined,
                          'Settings',
                          () => Navigator.pushNamed(context, '/settings'),
                          onForest: true,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Divider(height: 1, color: TableStyle.forestLine),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final narrow = box.maxWidth < 720;
                    return SingleChildScrollView(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1190),
                          child: Column(
                            children: [
                              if (narrow) ...[
                                SizedBox(
                                  width: double.infinity,
                                  height: (box.maxHeight * .55)
                                      .clamp(210.0, 490.0)
                                      .toDouble(),
                                  child: const _HeroArt(narrow: true),
                                ),
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    24,
                                    14,
                                    24,
                                    30,
                                  ),
                                  child: _HeroCopy(store, narrow: true),
                                ),
                              ] else
                                ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight: box.maxHeight
                                        .clamp(460.0, 780.0)
                                        .toDouble(),
                                  ),
                                  child: IntrinsicHeight(
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Expanded(
                                          flex: 9,
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 38,
                                            ),
                                            child: _HeroCopy(
                                              store,
                                              narrow: false,
                                            ),
                                          ),
                                        ),
                                        const Expanded(
                                          flex: 12,
                                          child: _HeroArt(narrow: false),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              if (store.saveFailed || store.economyUnavailable)
                                const Padding(
                                  padding: EdgeInsets.all(16),
                                  child: Text(
                                    'Device storage is unavailable. Preferences and results may be unavailable.',
                                    style: TextStyle(
                                      color: TableStyle.onForest,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ),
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
        semanticLabel: 'Polished wooden Pakidakali board with brass inlay and cowrie shells',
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
      FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerLeft,
        child: Text(
          'Pakidakali',
          style: TableStyle.title(
            narrow ? 46 : 77,
            const Color(0xfffff6df),
          ).copyWith(height: .97),
        ),
      ),
      SizedBox(height: narrow ? 8 : 16),
      const Text(
        'Cast the cowries and race your four tokens to the lotus.',
        style: TextStyle(color: Color(0xffd6dfcf), fontSize: 16, height: 1.45),
      ),
      SizedBox(height: narrow ? 18 : 24),
      Text(
        'Pass & Play  ·  Offline computer opponents',
        style: TableStyle.label(TableStyle.mutedOnForest),
      ),
      const SizedBox(height: 16),
      SizedBox(
        width: narrow ? double.infinity : 240,
        child: TableButton(
          'Play game',
          Icons.play_arrow_rounded,
          () => Navigator.pushNamed(context, '/modes'),
          gold: true,
        ),
      ),
      const SizedBox(height: 8),
      SizedBox(
        width: narrow ? double.infinity : 240,
        child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: TableStyle.gold,
            side: const BorderSide(color: TableStyle.gold),
            minimumSize: const Size(0, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: () => Navigator.pushNamed(context, '/shop'),
          icon: const Icon(Icons.storefront_outlined),
          label: const Text('Board Shop'),
        ),
      ),
      DailyClaim(store),
      if (store.lastResult != null)
        TextButton.icon(
          onPressed: () => Navigator.pushNamed(context, '/winner'),
          icon: const Icon(Icons.emoji_events_outlined),
          label: const Text('View result'),
          style: TextButton.styleFrom(foregroundColor: TableStyle.onForest),
        ),
    ],
  );
}
