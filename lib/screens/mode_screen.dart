import 'package:material_ui/material_ui.dart';

import '../utils/style.dart';
import '../widgets/chrome.dart';

class ModeScreen extends StatelessWidget {
  const ModeScreen({super.key});
  @override
  Widget build(BuildContext context) => PageShell(
    title: 'Game modes',
    onForest: true,
    width: 520,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Choose your game',
          style: TableStyle.title(38, TableStyle.onForest),
        ),
        const SizedBox(height: 22),
        _ModeCard(
          icon: Icons.groups_outlined,
          label: 'Pass & Play',
          detail: '2–4 people sharing one device',
          onTap: () => Navigator.pushNamed(context, '/setup'),
        ),
        const SizedBox(height: 14),
        _ModeCard(
          icon: Icons.smart_toy_outlined,
          label: 'Player vs Computer',
          detail: '1–3 computer opponents · Offline',
          onTap: () => Navigator.pushNamed(context, '/computer'),
        ),
      ],
    ),
  );
}

class _ModeCard extends StatelessWidget {
  final IconData icon;
  final String label, detail;
  final VoidCallback onTap;
  const _ModeCard({
    required this.icon,
    required this.label,
    required this.detail,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: Material(
      color: TableStyle.forest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: Color(0xff96815a)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Icon(icon, size: 27, color: TableStyle.gold),
            ),
            Ink(
              color: TableStyle.gold,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
                child: Column(
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: TableStyle.deep,
                        ),
                      ),
                    ),
                    Text(
                      detail,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 12,
                        color: TableStyle.deep,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
