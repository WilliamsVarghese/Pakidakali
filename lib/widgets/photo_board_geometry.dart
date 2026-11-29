import 'dart:ui';

import '../game_logic/board_path.dart';

/// Shared square layout for the wood, counters, highlights and hit testing.
/// Coordinates are normalized to the full table, including the four reserves.
abstract final class PhotoBoardGeometry {
  static const gridInset = .116;
  static const cellSize = (1 - 2 * gridInset) / 5;
  static const frameInset = .085;
  static const frame = Rect.fromLTRB(
    frameInset,
    frameInset,
    1 - frameInset,
    1 - frameInset,
  );
  static const reserveOffset = .038;

  static Offset point(double col, double row) =>
      Offset(gridInset + col * cellSize, gridInset + row * cellSize);

  static Offset center(Cell cell) => point(cell.col + .5, cell.row + .5);

  static Rect bounds(Cell cell, {double inset = 0}) => Rect.fromPoints(
    point(cell.col + inset, cell.row + inset),
    point(cell.col + 1 - inset, cell.row + 1 - inset),
  );

  static Offset reserve(int seat, int id) {
    final along = .5 + (id - 1.5) * .086;
    return switch (seat) {
      0 => Offset(along, 1 - reserveOffset),
      1 => Offset(reserveOffset, 1 - along),
      2 => Offset(1 - along, reserveOffset),
      3 => Offset(1 - reserveOffset, along),
      _ => throw RangeError.range(seat, 0, 3, 'seat'),
    };
  }
}
