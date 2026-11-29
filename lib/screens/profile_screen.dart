import 'package:material_ui/material_ui.dart';

import '../services/table_store.dart';
import '../utils/style.dart';
import '../widgets/chrome.dart';

class ProfileScreen extends StatefulWidget {
  final TableStore store;
  const ProfileScreen(this.store, {super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final name = TextEditingController(text: widget.store.profileName);
  bool saving = false;

  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  Future<void> save() async {
    if (saving) return;
    setState(() => saving = true);
    await widget.store.saveProfile(name.text);
    if (!mounted) return;
    if (widget.store.saveFailed) {
      setState(() => saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Device storage is unavailable. Your profile name is set for this session.',
          ),
        ),
      );
    } else {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) => PageShell(
    title: 'Player profile',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your profile', style: TableStyle.title(39)),
        const SizedBox(height: 18),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CircleAvatar(
                radius: 27,
                backgroundColor: TableStyle.forest,
                child: Icon(
                  Icons.person_outline_rounded,
                  color: TableStyle.gold,
                  size: 31,
                ),
              ),
              const SizedBox(height: 18),
              TextField(
                controller: name,
                maxLength: 24,
                textCapitalization: TextCapitalization.words,
                onSubmitted: (_) => save(),
                decoration: const InputDecoration(
                  labelText: 'Display name',
                  hintText: 'Player 1',
                ),
              ),
              const Text(
                'Used for the first player in new games on this device.',
                style: TextStyle(color: TableStyle.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        TableButton('Save profile', Icons.check_rounded, saving ? null : save),
      ],
    ),
  );
}
