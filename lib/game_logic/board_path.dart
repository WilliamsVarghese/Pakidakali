/// Grid coordinates are zero based, with (0, 0) at the top left.
typedef Cell = ({int row, int col});

abstract final class BoardPath {
  static const int finish = 24;
  static const int reserve = -1;
  static const Cell center = (row: 2, col: 2);

  // From the south seat, travel counterclockwise outside and clockwise inside.
  static const List<int> _south = [
    22,
    23,
    24,
    19,
    14,
    9,
    4,
    3,
    2,
    1,
    0,
    5,
    10,
    15,
    20,
    21,
    16,
    11,
    6,
    7,
    8,
    13,
    18,
    17,
    12,
  ];

  static final List<List<Cell>> routes = List.generate(4, (seat) {
    return List.unmodifiable(
      _south.map((index) {
        var row = index ~/ 5;
        var col = index % 5;
        for (var i = 0; i < seat; i++) {
          (row, col) = (col, 4 - row);
        }
        return (row: row, col: col);
      }),
    );
  });
  static final Set<Cell> safe = {
    center,
    for (final route in routes) route.first,
  };

  static List<int> seats(int count) => switch (count) {
    2 => [0, 2],
    3 => [0, 1, 2],
    4 => [0, 1, 2, 3],
    _ => throw ArgumentError.value(count, 'count', 'Choose 2 to 4 players'),
  };
}
