# Pakidakali · പകിടകളി

Pakidakali is an offline Indian board game built with Flutter for Android and web. Cast four cowrie shells, choose which counter to advance, and race to bring all four counters to the lotus at the center of a wooden board.

| Game room | Playing table | Board shop |
| :---: | :---: | :---: |
| ![Game room with a wooden board and play options](docs/screenshots/home.png) | ![Playable board with counters and cowrie throw controls](docs/screenshots/game.png) | ![Board shop with collectible finishes and coin prices](docs/screenshots/shop.png) |

## At the table

- **Pass & Play** lets two to four people share a device. **Player vs Computer** supports one to three offline opponents on Easy, Medium, or Hard.
- **Pakida Coins** unlock six board styles, from Classic Wood to Neon Galaxy. Start with 500 coins, claim a daily reward, and earn coins from completed computer matches.
- **Local profiles** keep your preferences, collection, and completed match statistics on the device. Leaving a match or reopening the app discards unfinished play.

## How to play

1. Select **Play Now**, choose a mode, and set up the players.
2. Select **Throw Cowries**. Each open shell scores one point. Four closed shells score eight. A throw of 1, 4, or 8 can bring a counter from reserve onto its starting square.
3. Tap a highlighted counter or destination. Follow the outer ring and then the inner ring toward the lotus. Landing on opponents outside the marked safe squares sends them back to reserve.
4. A capture or a throw of 4 or 8 earns a bonus throw. If no move is legal, play passes. Each counter needs an exact throw to finish. The first player to finish all four wins.

## Run locally

Install Flutter with the Android SDK or Chrome, then run the following from the project root.

~~~sh
flutter pub get
flutter devices
~~~

| Target | Command |
| --- | --- |
| Android phone or emulator | `flutter run -d <android-device-id>` |
| Chrome | `flutter run -d chrome` |
| Installable Android APK | `flutter build apk --release` |
| Web build with bundled renderer | `flutter build web --release --no-web-resources-cdn` |

The APK is written to `build/app/outputs/flutter-apk/app-release.apk`. Configure a release signing key before store distribution. Serve `build/web` over HTTP for the browser version.

## Development

| Directory | Responsibility |
| --- | --- |
| [Game logic](lib/game_logic/) | Board paths, cowrie scoring, legal moves, captures, and computer decisions |
| [Screens](lib/screens/) | Game setup, match flow, shop, profile, and results |
| [Widgets](lib/widgets/) | Board rendering, counter and shell animations, and shared controls |
| [Services](lib/services/) | Local preferences, rewards, sound, and vibration |
| [Assets](assets/) | Bundled artwork, audio, fonts, and font licenses |
| [Tests](test/) | Rules, simulations, purchases, navigation, and responsive layouts |

Run `flutter analyze` and `flutter test` to check the project.
