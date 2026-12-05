import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/game_screen.dart';
import 'screens/home_screen.dart';
import 'screens/mode_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/rules_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/shop_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/setup_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/winner_screen.dart';
import 'services/table_store.dart';
import 'utils/style.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final font in [
      'DMSerifText',
      'Roboto',
      'Cinzel',
      'Outfit',
      'NotoSansMalayalam',
    ]) {
      yield LicenseEntryWithLineBreaks([
        font,
      ], await rootBundle.loadString('assets/fonts/$font-LICENSE.txt'));
    }
  });
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: TableStyle.deep,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  runApp(ChowkaBaraApp(store: TableStore()));
}

class ChowkaBaraApp extends StatefulWidget {
  final TableStore store;
  const ChowkaBaraApp({super.key, required this.store});
  @override
  State<ChowkaBaraApp> createState() => _ChowkaBaraAppState();
}

class _ChowkaBaraAppState extends State<ChowkaBaraApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.store.foreground(false);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) =>
      widget.store.foreground(state == AppLifecycleState.resumed);
  @override
  Widget build(BuildContext context) {
    final store = widget.store;
    return MaterialApp(
      title: 'Pakidakali',
      debugShowCheckedModeBanner: false,
      theme: TableStyle.theme,
      // Bootstrap exactly one route. A cold /game URL has no in-memory table.
      onGenerateInitialRoutes: (location) => [
        MaterialPageRoute<void>(
          settings: const RouteSettings(name: '/'),
          builder: (_) => SplashScreen(store, destination: location),
        ),
      ],
      routes: {
        '/home': (_) => HomeScreen(store),
        '/stats': (_) => StatsScreen(store),
        '/shop': (_) => ShopScreen(store),
        '/profile': (_) => ProfileScreen(store),
        '/modes': (_) => const ModeScreen(),
        '/computer': (_) => SetupScreen(store, vsComputer: true),
        '/setup': (_) => SetupScreen(store),
        '/rules': (_) => const RulesScreen(),
        '/settings': (_) => SettingsScreen(store),
      },
      onGenerateRoute: (settings) {
        final game = store.game;
        if (settings.name == '/game' && game != null && !game.won) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => GameScreen(store, initialGame: game),
          );
        }
        final result = store.lastResult;
        if (settings.name == '/winner' && result != null) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => WinnerScreen(store, match: result),
          );
        }
        return MaterialPageRoute<void>(
          settings: const RouteSettings(name: '/home'),
          builder: (_) => HomeScreen(store),
        );
      },
    );
  }
}
