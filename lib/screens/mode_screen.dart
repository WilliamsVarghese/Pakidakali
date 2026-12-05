import 'package:material_ui/material_ui.dart';

import '../utils/style.dart';
import '../widgets/chrome.dart';
import '../widgets/heritage.dart';
import '../widgets/shells.dart';

class ModeScreen extends StatelessWidget {
  const ModeScreen({super.key});
  @override
  Widget build(BuildContext context) => PageShell(
    title: 'Game modes',
    onForest: true,
    width: 580,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: TableStyle.panel(),
          child: Column(
            children: [
              const Cowries(),
              Text('Choose your game', style: TableStyle.title(29)),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SectionHeading('GAME MODES'),
        const SizedBox(height: 12),
        const ModeCards(),
      ],
    ),
  );
}
