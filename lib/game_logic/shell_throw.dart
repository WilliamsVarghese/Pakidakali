import 'dart:math';

/// Each bit represents one shell, with 1 meaning its mouth faces up.
class ShellThrow {
  final int mask;
  ShellThrow(this.mask) {
    RangeError.checkValueInInterval(mask, 0, 15, 'mask');
  }

  factory ShellThrow.random(Random random) => ShellThrow(random.nextInt(16));

  bool mouthUp(int shell) => (mask & (1 << shell)) != 0;
  int get score {
    final mouths = List.generate(4, mouthUp).where((up) => up).length;
    return mouths == 0 ? 8 : mouths;
  }

  bool get bonus => score == 4 || score == 8;
  bool get allowsEntry => score == 1 || bonus;
}
