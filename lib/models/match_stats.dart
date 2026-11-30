enum Difficulty {
  easy('Easy'),
  medium('Medium'),
  hard('Hard');

  final String label;
  const Difficulty(this.label);
}

/// Timestamps are wall-clock time. Older saves have no recorded start time.
class MatchStats {
  final int? startedAt, endedAt;
  final int throws, moves, captures;
  const MatchStats({
    this.startedAt,
    this.endedAt,
    this.throws = 0,
    this.moves = 0,
    this.captures = 0,
  });

  factory MatchStats.start() =>
      MatchStats(startedAt: DateTime.now().millisecondsSinceEpoch);

  MatchStats thrown() => MatchStats(
    startedAt: startedAt,
    throws: throws + 1,
    moves: moves,
    captures: captures,
  );

  MatchStats moved(int captured, bool won) => MatchStats(
    startedAt: startedAt,
    endedAt: won ? DateTime.now().millisecondsSinceEpoch : null,
    throws: throws,
    moves: moves + 1,
    captures: captures + captured,
  );

  Duration? get duration {
    if (startedAt == null || endedAt == null) return null;
    final delta = endedAt! - startedAt!;
    return Duration(milliseconds: delta < 0 ? 0 : delta);
  }

  Map<String, dynamic> toJson() => {
    'start': startedAt,
    'end': endedAt,
    'throws': throws,
    'moves': moves,
    'captures': captures,
  };

  factory MatchStats.fromJson(Map data) {
    final result = MatchStats(
      startedAt: data['start'] as int?,
      endedAt: data['end'] as int?,
      throws: data['throws'] as int,
      moves: data['moves'] as int,
      captures: data['captures'] as int,
    );
    if (result.throws < 0 || result.moves < 0 || result.captures < 0) {
      throw const FormatException('Invalid match totals');
    }
    return result;
  }
}
