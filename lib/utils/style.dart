import 'package:material_ui/material_ui.dart';

abstract final class TableStyle {
  static const paper = Color(0xfff6f3ea);
  static const card = Color(0xfffffcf4);
  static const forest = Color(0xff163e35);
  static const deep = Color(0xff102f29);
  static const onForest = Color(0xfffcf4e3);
  static const mutedOnForest = Color(0xffcbd6c6);
  static const forestLine = Color(0xff597668);
  static const text = Color(0xff263b32);
  static const muted = Color(0xff626d61);
  static const gold = Color(0xffe3bf7c);
  static const line = Color(0xffdcd9cc);
  static const seats = [
    Color(0xffbd382f),
    Color(0xff187d59),
    Color(0xff286eb1),
    Color(0xffdba329),
  ];
  static const seatNames = ['Vermilion', 'Jade', 'Indigo', 'Marigold'];

  static TextStyle title(double size, [Color color = text]) => TextStyle(
    fontFamily: 'DM Serif Text',
    fontWeight: FontWeight.w400,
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
    fontFamily: 'Table Sans',
    colorScheme: ColorScheme.fromSeed(
      seedColor: forest,
      primary: forest,
      surface: paper,
      onSurface: text,
      secondary: const Color(0xff956b32),
    ),
    scaffoldBackgroundColor: paper,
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
