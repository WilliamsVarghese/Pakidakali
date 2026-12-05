import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../utils/style.dart';
import 'ornament.dart';
import 'heritage.dart';
import 'table_backdrop.dart';

class TableButton extends StatefulWidget {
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
  State<TableButton> createState() => _TableButtonState();
}

class _TableButtonState extends State<TableButton> {
  bool down = false;
  @override
  Widget build(BuildContext context) {
    final gold = widget.gold;
    return Listener(
      onPointerDown: (_) => setState(() => down = true),
      onPointerCancel: (_) => setState(() => down = false),
      onPointerUp: (_) => setState(() => down = false),
      child: AnimatedScale(
        scale: down && widget.onPressed != null ? .975 : 1,
        duration: TableStyle.motion(context, 110),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: gold
                ? const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color(0xfff6dba0),
                      TableStyle.gold,
                      Color(0xffc69953),
                    ],
                  )
                : null,
            color: gold ? null : TableStyle.forest,
            boxShadow: TableStyle.shadow,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: gold ? const Color(0xfff7dfa5) : TableStyle.forestLine,
            ),
          ),
          child: FilledButton.icon(
            onPressed: widget.onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              foregroundColor: gold ? TableStyle.deep : TableStyle.paper,
              minimumSize: const Size(90, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9),
              ),
              textStyle: const TextStyle(
                fontFamily: 'Outfit',
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            icon: Icon(widget.icon, size: 20),
            label: Text(widget.text),
          ),
        ),
      ),
    );
  }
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
      foregroundColor: TableStyle.onForest,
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
  final String? section;
  final IconData backIcon;
  final String backLabel;
  final EdgeInsets padding;
  const PageShell({
    super.key,
    required this.title,
    required this.child,
    this.width = 640,
    this.section,
    this.backIcon = Icons.arrow_back_rounded,
    this.backLabel = 'Back',
    this.padding = const EdgeInsets.fromLTRB(16, 16, 16, 20),
    this.action,
    this.back,
    this.onForest = false,
  });
  @override
  Widget build(BuildContext context) {
    final page = Scaffold(
      bottomNavigationBar: section == null ? null : HeritageNav(section!),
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
                              backIcon,
                              backLabel,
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
                    padding: padding,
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
  String action, {
  Widget? artwork,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: TableStyle.deep,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: TableStyle.brass),
        ),
        icon: artwork == null
            ? const Rosette(size: 32)
            : TweenAnimationBuilder<double>(
                tween: Tween(begin: .65, end: 1),
                duration: TableStyle.motion(ctx, 480),
                curve: Curves.easeOutBack,
                builder: (_, v, child) =>
                    Transform.scale(scale: v, child: child),
                child: Center(heightFactor: 1, child: artwork),
              ),
        title: Text(title, style: TableStyle.title(24, TableStyle.gold)),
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
