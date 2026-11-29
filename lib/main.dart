import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/game_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/rules_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/setup_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/winner_screen.dart';
import 'services/table_store.dart';
import 'utils/style.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(() async* {
    for (final font in ['DMSerifText', 'Roboto']) {
      yield LicenseEntryWithLineBreaks([
        font,
      ], await rootBundle.loadString('assets/fonts/$font-LICENSE.txt'));
    }
  });
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: TableStyle.paper,
      systemNavigationBarIconBrightness: Brightness.dark,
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
      title: 'Chowka Bara',
      debugShowCheckedModeBanner: false,
      theme: TableStyle.theme,
      home: SplashScreen(store),
      routes: {
        '/home': (_) => HomeScreen(store),
        '/profile': (_) => ProfileScreen(store),
        '/setup': (_) => SetupScreen(store),
        '/game': (_) =>
            store.canContinue ? GameScreen(store) : HomeScreen(store),
        '/winner': (_) =>
            store.game?.won == true ? WinnerScreen(store) : HomeScreen(store),
        '/rules': (_) => const RulesScreen(),
        '/settings': (_) => SettingsScreen(store),
      },
    );
  }
}
