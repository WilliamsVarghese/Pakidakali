import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/style.dart';
import 'ornament.dart';
import 'table_backdrop.dart';

class TableButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool gold;
  const TableButton(
    this.text,
    this.icon,
    this.onPressed, {
    super.key,
    this.gold = false,
  });
  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: gold ? TableStyle.gold : TableStyle.forest,
      foregroundColor: gold ? TableStyle.deep : Colors.white,
      minimumSize: const Size(130, 52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
    ),
    icon: Icon(icon, size: 21),
    label: Text(text),
  );
}

class RoundAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool onForest;
  const RoundAction(
    this.icon,
    this.label,
    this.onTap, {
    super.key,
    this.onForest = false,
  });
  @override
  Widget build(BuildContext context) => IconButton.outlined(
    tooltip: label,
    onPressed: onTap,
    icon: Icon(icon, size: 20),
    style: IconButton.styleFrom(
      foregroundColor: onForest ? TableStyle.onForest : TableStyle.forest,
      side: BorderSide(
        color: onForest ? TableStyle.forestLine : TableStyle.line,
      ),
      minimumSize: const Size(44, 44),
    ),
  );
}

class PageShell extends StatelessWidget {
  final String title;
  final Widget child;
  final double width;
  final Widget? action;
  final VoidCallback? back;
  final bool onForest;
  const PageShell({
    super.key,
    required this.title,
    required this.child,
    this.width = 640,
    this.action,
    this.back,
    this.onForest = false,
  });
  @override
  Widget build(BuildContext context) {
    final page = Scaffold(
      backgroundColor: onForest ? TableStyle.forest : null,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (onForest) const Positioned.fill(child: TableBackdrop()),
          SafeArea(
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: onForest
                            ? TableStyle.forestLine
                            : TableStyle.line,
                      ),
                    ),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1180),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        child: Row(
                          children: [
                            RoundAction(
                              Icons.arrow_back_rounded,
                              'Back',
                              back ?? () => Navigator.pop(context),
                              onForest: onForest,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                title,
                                style: TableStyle.title(
                                  24,
                                  onForest
                                      ? TableStyle.onForest
                                      : TableStyle.text,
                                ),
                              ),
                            ),
                            action ??
                                const Rosette(
                                  size: 29,
                                  color: Color(0xff987344),
                                ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(18, 24, 18, 32),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: width),
                        child: child,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (!onForest) return page;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: TableStyle.forest,
      ),
      child: page,
    );
  }
}

class PaperCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const PaperCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(20),
  });
  @override
  Widget build(BuildContext context) => Material(
    color: TableStyle.card,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: TableStyle.line),
    ),
    clipBehavior: Clip.antiAlias,
    child: SizedBox(
      width: double.infinity,
      child: Padding(padding: padding, child: child),
    ),
  );
}

Future<bool> confirmAction(
  BuildContext context,
  String title,
  String message,
  String action,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: TableStyle.title(27)),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;

void openGame(BuildContext context) =>
    Navigator.of(context)
        .pushNamedAndRemoveUntil('/game', ModalRoute.withName('/home'));

void openHome(BuildContext context) =>
    Navigator.of(context).pushNamedAndRemoveUntil('/home', (_) => false);
