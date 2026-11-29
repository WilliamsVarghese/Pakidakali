import 'package:material_ui/material_ui.dart';

import '../services/table_store.dart';
import '../utils/style.dart';
import '../widgets/ornament.dart';

class SplashScreen extends StatefulWidget {
  final TableStore store;
  const SplashScreen(this.store, {super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    await Future.wait([
      widget.store.load(),
      Future<void>.delayed(const Duration(milliseconds: 1050)),
    ]);
    if (!mounted) return;
    widget.store.foreground(
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed,
    );
    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: TableStyle.deep,
    body: Stack(
      fit: StackFit.expand,
      children: [
        Opacity(
          opacity: .34,
          child: Image.asset('assets/art/walnut.jpg', fit: BoxFit.cover),
        ),
        Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 800),
            builder: (context, t, child) => Opacity(
              opacity: t,
              child: Transform.scale(scale: .88 + .12 * t, child: child),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Rosette(size: 68),
                const SizedBox(height: 23),
                Text(
                  'CHOWKA BARA',
                  style: TableStyle.title(
                    36,
                    TableStyle.paper,
                  ).copyWith(letterSpacing: 2),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}
