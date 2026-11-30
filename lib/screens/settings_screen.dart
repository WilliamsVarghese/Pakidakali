import 'package:material_ui/material_ui.dart';

import '../services/table_store.dart';
import '../utils/style.dart';
import '../widgets/chrome.dart';

class SettingsScreen extends StatelessWidget {
  final TableStore store;
  const SettingsScreen(this.store, {super.key});
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: store,
    builder: (context, _) => PageShell(
      title: 'Settings',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Table preferences', style: TableStyle.title(39)),
          const SizedBox(height: 20),
          PaperCard(
            padding: const EdgeInsets.symmetric(vertical: 7, horizontal: 4),
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.volume_up_outlined),
                  title: const Text('Sound effects'),
                  subtitle: const Text('Cowries, tokens and captures'),
                  value: store.sound,
                  onChanged: (v) => store.settings(newSound: v),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.music_note_outlined),
                  title: const Text('Music'),
                  subtitle: const Text('Soft plucked strings'),
                  value: store.music,
                  onChanged: (v) => store.settings(newMusic: v),
                ),
                SwitchListTile(
                  secondary: const Icon(Icons.vibration_rounded),
                  title: const Text('Vibration'),
                  subtitle: const Text('Touch feedback on supported devices'),
                  value: store.vibration,
                  onChanged: (v) => store.settings(newVibration: v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const PaperCard(
            child: Row(
              children: [
                Icon(Icons.palette_outlined, color: TableStyle.forest),
                SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Board theme',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        'Classic walnut · More themes coming later',
                        style: TextStyle(color: TableStyle.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          PaperCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: const Text('How to play'),
              trailing: const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.pushNamed(context, '/rules'),
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: store.game != null && !store.game!.won
                ? () async {
                    if (await confirmAction(
                      context,
                      'Restart this game?',
                      'All tokens will return to their reserves. Player names and seats will be kept.',
                      'Restart',
                    )) {
                      if (!context.mounted || store.game == null) return;
                      store.restart(store.game!);
                      openGame(context);
                    }
                  }
                : null,
            icon: const Icon(Icons.restart_alt_rounded),
            label: const Text('Restart current game'),
          ),
        ],
      ),
    ),
  );
}
