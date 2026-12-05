import 'package:material_ui/material_ui.dart';

abstract final class TableStyle {
  static const paper = Color(0xfff6ebd5);
  static const card = Color(0xff193d30);
  static const forest = Color(0xff193d30);
  static const deep = Color(0xff0b211a);
  static const onForest = Color(0xfff6ebd5);
  static const mutedOnForest = Color(0xffcbd6c6);
  static const forestLine = Color(0xff597668);
  static const text = Color(0xfff6ebd5);
  static const muted = Color(0xffbdcaba);
  static const gold = Color(0xffebc477);
  static const line = Color(0xff4b5c46);
  static const brass = Color(0xffa87640);
  static const margin = 16.0;
  static const bevel = 12.0;
  static const shadow = [
    BoxShadow(color: Color(0x65000000), blurRadius: 14, offset: Offset(0, 5)),
  ];
  static Duration motion(BuildContext c, [int ms = 240]) =>
      MediaQuery.disableAnimationsOf(c)
      ? Duration.zero
      : Duration(milliseconds: ms);
  static BoxDecoration panel({bool lit = false}) => BoxDecoration(
    color: forest,
    borderRadius: BorderRadius.circular(bevel),
    border: Border.all(color: lit ? gold : line),
    boxShadow: shadow,
  );
  static const seats = [
    Color(0xffbd4438),
    Color(0xff187d59),
    Color(0xff286eb1),
    Color(0xffdba329),
  ];
  static const seatNames = ['Vermilion', 'Jade', 'Indigo', 'Marigold'];

  static TextStyle title(double size, [Color color = text]) => TextStyle(
    fontFamily: 'Cinzel',
    fontFamilyFallback: const ['Noto Sans Malayalam'],
    fontWeight: FontWeight.w600,
    fontSize: size,
    height: 1.06,
    letterSpacing: -size * .035,
    color: color,
  );
  static TextStyle label([Color color = muted]) => TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.6,
    color: color,
  );

  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    fontFamily: 'Outfit',
    fontFamilyFallback: const ['Noto Sans Malayalam'],
    colorScheme: ColorScheme.fromSeed(
      seedColor: forest,
      brightness: Brightness.dark,
      primary: gold,
      onPrimary: deep,
      surface: forest,
      onSurface: text,
      secondary: const Color(0xff956b32),
    ),
    scaffoldBackgroundColor: deep,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: card,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: line),
      ),
    ),
    dividerColor: line,
  );
}
