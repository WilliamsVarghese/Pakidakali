import 'package:material_ui/material_ui.dart';

import '../services/table_store.dart';
import '../utils/style.dart';
import '../widgets/chrome.dart';
import '../widgets/heritage.dart';
import '../widgets/pakida_coin.dart';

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
    section: '/profile',
    onForest: true,
    action: CoinBalance(widget.store.wallet.balance),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: TableStyle.panel(lit: true),
          child: Column(
            children: [
              const Medallion(Icons.person_outline_rounded, size: 64),
              const SizedBox(height: 10),
              Text(
                widget.store.profileName.isEmpty
                    ? 'Guest player'
                    : widget.store.profileName,
                style: TableStyle.title(26),
              ),
              Text(
                '${widget.store.wallet.owned.length} of 6 boards owned',
                style: const TextStyle(color: TableStyle.muted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const SectionHeading('PLAYER DETAILS'),
        const SizedBox(height: 10),
        PaperCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
        TableButton(
          'Save profile',
          Icons.check_rounded,
          saving ? null : save,
          gold: true,
        ),
      ],
    ),
  );
}
