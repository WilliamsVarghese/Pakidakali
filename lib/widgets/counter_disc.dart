import 'package:material_ui/material_ui.dart';

/// Transparent wood-counter sprites share the camera angle and light of the table.
class CounterDisc extends StatelessWidget {
  static const _files = ['red', 'green', 'blue', 'yellow'];
  final int seat;
  final double size;
  final int? number;
  final bool highlighted, flashing, selected;

  const CounterDisc({
    super.key,
    required this.size,
    required this.seat,
    this.number,
    this.highlighted = false,
    this.flashing = false,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: size * .09,
          right: size * .01,
          bottom: size * .035,
          height: size * .74,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.all(
                Radius.elliptical(size, size * .8),
              ),
              boxShadow: [
                BoxShadow(
                  color: const Color(0x9c190d06),
                  offset: Offset(size * .04, size * .045),
                  blurRadius: size * .09,
                ),
              ],
            ),
          ),
        ),
        if (highlighted || flashing)
          Container(
            width: size,
            height: size * .91,
            decoration: BoxDecoration(
              color: flashing
                  ? const Color(0xfff6ebd5)
                  : const Color(0xffe6bb6f),
              border: Border.all(
                color: selected
                    ? const Color(0xfffff3cc)
                    : const Color(0xff8c642d),
                width: selected ? 1.8 : 1,
              ),
              borderRadius: BorderRadius.circular(size),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xbbe9c578),
                  blurRadius: size * .13,
                ),
              ],
            ),
          ),
        Image.asset(
          'assets/art/counter-${_files[seat]}.png',
          width: size * (highlighted || flashing ? .86 : 1),
          height: size * (highlighted || flashing ? .78 : .91),
          fit: BoxFit.fill,
          filterQuality: FilterQuality.medium,
          excludeFromSemantics: true,
        ),
        if (number != null)
          ExcludeSemantics(
            child: Padding(
              padding: EdgeInsets.only(bottom: size * .10),
              child: Text(
                '$number',
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  color: const Color(0xfffff6de),
                  fontSize: size * .39,
                  height: 1,
                  fontWeight: FontWeight.w600,
                  shadows: const [
                    Shadow(
                      color: Color(0xff4e341c),
                      offset: Offset(0, 1),
                      blurRadius: 2,
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
