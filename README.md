# Pakidakali

An Android-first, offline Flutter game for solo play against the computer or two to four people sharing one device. The playing surface shows the reference wooden board from directly above. Four reserve areas sit around its square brass grid on a forest-green game screen. The app includes an animated splash, game room, setup, game table, winner screen, illustrated rules and settings.

## Run on Android

The project was developed with Flutter 3.50.1 and Dart 3.14. Set up the Android SDK, enable USB debugging on a phone or start an emulator, then run these commands from the project root.

```sh
flutter doctor -v
flutter pub get
flutter devices
flutter run -d <android-device-id>
```

Replace the device ID with the Android entry from `flutter devices`. On this Windows machine, Flutter is installed at `D:\flutter\bin\flutter.bat`. If Flutter is missing from PATH, use that executable in place of `flutter`.

To build an installable APK, run `flutter build apk --release`. Its output is `build/app/outputs/flutter-apk/app-release.apk`. This first version uses the local debug signing key for test installations. Configure your release signing key in `android/app/build.gradle.kts` for store distribution.

After installation, the Android game runs in airplane mode. Fonts, photography, wood texture, shell sounds and music are bundled in the app. Match and preference data stay on the device. Downloading development dependencies initially requires a connection.

For a browser preview, use `flutter run -d chrome`. To serve a static build with the Flutter renderer included locally, use `flutter build web --release --no-web-resources-cdn` and serve `build/web` over HTTP.

## Play a match

1. Select **Play Now**, then **Pass & Play** for two to four people sharing a device, or **Player vs Computer** for an offline match. In solo setup, choose one to three opponents, your name, your token color, and Easy, Medium, or Hard difficulty. Easy chooses randomly, Medium weighs immediate moves, and Hard also considers the next throw and the likely reply.
2. Select **Throw shells**. Each of four shells is independently mouth-up or mouth-down. One through four open mouths score 1 through 4. Four closed shells score 8.
3. Tap a highlighted counter or its illuminated destination square. A throw of 1, 4 or 8 can enter a reserve token. Entry consumes the entire throw and places the token on its owner's crossed square. Pieces already on the board can move the full score.
4. When a choice is available, small arrows show the available steps around the outer ring, into the inner ring, and toward the lotus. The four crossed edge squares and the lotus are safe. Tokens may share a square. Landing on an unsafe square returns every opposing token there to reserve.
5. A capture, a 4 or an 8 grants one extra throw. A turn with no legal move passes immediately, including on bonus scores. An exact throw is required to finish. The first player to finish four tokens wins.

Each route visits 16 outer cells, eight inner cells and the center. Two-player matches use opposite seats. This version allows entry to the inner ring before a player's first capture. The outer and inner circuit directions follow the five-square-board tradition described in the [Vidyaranya Kannada Kuta rules](https://www.vidyaranyakannadakuta.org/downloads/2013/olympiadrules/Chowka_Bhara_Rules.pdf).

Use the gear on the home screen or game table for settings and rules. The pause button on the table opens the match menu. The home profile saves a display name locally and fills the first seat in new games. **Main Menu** asks for confirmation before discarding the current match. Cancel returns to the same turn. Refreshing or closing the app ends an unfinished match. **View result** reopens the latest completed match. Restart keeps names and seats. Settings remember sound, music and haptic preferences. The Home, Shop, Statistics and Profile tabs share an offline heritage dashboard. Statistics shows the latest completed match. The Board Shop previews six surfaces. Classic Wood is free. Buy other boards with Pakida Coins and equip any owned board. Each device or browser profile starts with 500 coins, and the home menu offers a daily gift of 50. Winning an AI match pays 25, 50 or 100 coins on Easy, Medium or Hard. A completed AI loss pays 10. Pass & Play and abandoned matches earn zero.

## Source layout

```text
lib/
  main.dart                    App entry point, routes and lifecycle
  models/
    player.dart                Human and computer seats and token models
    match_stats.dart           Difficulty and recorded match statistics
    game_state.dart            Immutable match match state and completed-result validation
  game_logic/
    board_path.dart            Cell coordinates, seat rotations and safe squares
    computer_player.dart       Offline move scoring and one-throw lookahead
    shell_throw.dart           Random shell orientations and scoring
    game_rules.dart            Legal moves, captures, turn changes and wins
  screens/
    splash_screen.dart         Launch animation and loading
    home_screen.dart           Game room, profile and settings
    mode_screen.dart           Local and computer game selection
    setup_screen.dart          Player counts and names
    game_screen.dart           Input, animation sequencing and pause menu
    rules_screen.dart          Illustrated instructions
    settings_screen.dart       Audio, haptics, restart and theme
    winner_screen.dart         Winner celebration and rematch
  widgets/
    wooden_board.dart          Board geometry, token layout and interactions
    photo_board_geometry.dart  Square cells, hit targets and symmetric reserves
    board_surface.dart          Maps the photographed wood to the upright grid
    board_finish.dart          Projected move arrows and destination outlines
    counter_disc.dart          Transparent wood pieces and selection rings
    shells.dart                Cowrie rendering and throw motion
    ornament.dart              Lotus and brand mark
    chrome.dart                Shared page layout, buttons and dialogs
  services/
    table_store.dart           Serialized local writes and preferences
    table_audio.dart           Sound, looping music and vibration
  utils/
    style.dart                 Colors, typography and theme
assets/
  art/                         Home and playing-table artwork, counters and texture
  audio/                       Bundled sound effects and music loop
  fonts/                       Offline fonts and licenses
android/                       Android host and Gradle configuration
web/                           Browser host and app icons
test/                          Rule simulations and screen-flow tests
```

## Extending the game

- **Change a house rule** in `game_rules.dart` or `shell_throw.dart`, then update the illustrated rules and corresponding tests. Board positions use route progress from 0 to 24, with −1 for reserve. Saved games carry a version number, so route or format changes can be migrated explicitly.
- **Adjust the board** in `photo_board_geometry.dart` to change the square grid and reserve layout. `board_surface.dart` maps the original wood and inlay from `assets/art/playing-table.jpg` into those cells. `wooden_board.dart` uses the same mapping for stacked counters, tap targets, move hints and animation endpoints. `board_path.dart` defines the route once and rotates it for each seat.
- **Change the visual identity** in `style.dart`, `ornament.dart` and `assets/art/`. The home illustration and playable wood come from the same scene. Flutter draws the square board face, move hints and counters on the forest-green game screen.
- **Tune movement or throw timing** in `game_screen.dart`. The controller updates the in-memory roll or move before animating it. The rules engine has no Flutter or storage dependencies.

## Verify

```sh
flutter analyze
flutter test
```

The tests cover all 16 shell combinations, connected paths for every seat, safe and unsafe stacks, entry, bonus throws, overshoots, exact wins and completed-result validation. Seeded simulations play 30 complete matches. Widget tests exercise game setup, pausing, leaving the table, legacy data cleanup, the winning move and a rematch.

Match duration is wall-clock time from setup to the winning move, including breaks. Completed results from older versions remain available. Upgrading removes unfinished saves.
