import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/table_store.dart';
import '../utils/style.dart';
import '../widgets/launch_crest.dart';

class SplashScreen extends StatefulWidget {
  final TableStore store;
  final String destination;
  const SplashScreen(this.store, {super.key, this.destination = '/'});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final _reveal = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1150),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (_started) {
      if (reduced && _reveal.isAnimating) {
        _reveal.stop(canceled: false);
        _reveal.value = 1;
      }
      return;
    }
    _started = true;
    if (reduced) _reveal.value = 1;
    _open();
  }

  Future<void> _open() async {
    // Load preferences and migrate any completed result during the reveal.
    try {
      await Future.wait([widget.store.load(), _reveal.forward().orCancel]);
    } on TickerCanceled {
      return;
    }
    if (!mounted) return;
    widget.store.foreground(
      WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed,
    );
    final nav = Navigator.of(context);
    nav.pushNamedAndRemoveUntil('/home', (_) => false);
    const pages = {
      '/profile',
      '/settings',
      '/rules',
      '/modes',
      '/shop',
      '/stats',
      '/setup',
      '/computer',
    };
    if (pages.contains(widget.destination) ||
        (widget.destination == '/winner' && widget.store.lastResult != null)) {
      nav.pushNamed(widget.destination);
    }
  }

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: TableStyle.deep,
      ),
      child: Scaffold(
        backgroundColor: TableStyle.deep,
        body: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0, -.22),
              radius: .96,
              colors: [Color(0xff295748), TableStyle.deep, Color(0xff091f1b)],
              stops: [0, .72, 1],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: CustomPaint(
                painter: const LaunchBorder(),
                child: LayoutBuilder(
                  builder: (context, box) {
                    final compact = box.maxHeight < 440;
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        Positioned.fill(
                          bottom: compact ? 33 : 54,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  LaunchCrest(
                                    reveal: _reveal,
                                    size: compact ? 94 : 148,
                                  ),
                                  SizedBox(height: compact ? 14 : 26),
                                  Text(
                                    'PAKIDAKALI',
                                    style: TableStyle.title(
                                      46,
                                      TableStyle.onForest,
                                    ).copyWith(letterSpacing: 2.4),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: compact ? 16 : 38,
                          left: 24,
                          right: 24,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 208,
                                height: 16,
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  color: TableStyle.deep,
                                  border: Border.all(
                                    color: const Color(0xffb49961),
                                  ),
                                ),
                                child: ExcludeSemantics(
                                  child: LinearProgressIndicator(
                                    borderRadius: BorderRadius.zero,
                                    value: reduced ? 1 : null,
                                    color: TableStyle.gold,
                                    backgroundColor: const Color(0xff476054),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Opening the game room',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: TableStyle.mutedOnForest,
                                  fontSize: 12,
                                  letterSpacing: .7,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
