import 'dart:math';

import 'puzzle.dart';

/// A group of levels in the level sheet, easiest first.
enum Tier {
  /// L + 3 random lines, start on a circle.
  lines('Lines', 1, 11),

  /// Random triangulated dots, ~1/5 of the lines removed, scattered start.
  mesh('Mesh', 12, 20),

  /// Mesh with every triangle line kept: stiffer, fewer ways to fold.
  allLines('Mesh · all lines', 21, 25),

  /// All lines kept and more dots than any other level.
  moreDots('Mesh · more dots', 26, 30);

  const Tier(this.label, this.first, this.last);
  final String label;
  final int first;
  final int last;
}

/// What each level is made of. One ladder: every level is a bit harder than
/// the one before.
abstract final class Levels {
  static const lineLevels = 11;
  static const count = 30;

  static Tier tierOf(int level) => Tier.values.firstWhere(
    (t) => level <= t.last,
    orElse: () => Tier.values.last,
  );

  static bool isMesh(int level) => level > lineLevels;

  static int _linesFor(int level) => level + 3;

  /// Mesh dot counts for levels 12..30. The all-lines levels start at 49
  /// dots so level 21 is still a step up from level 20.
  static const _meshDots = [
    25, 30, 36, 42, 49, 56, 64, 72, 81, // mesh
    49, 56, 64, 72, 81, // all lines
    90, 95, 100, 105, 110, // more dots
  ];

  static int dots(int level) {
    if (isMesh(level)) return _meshDots[level - lineLevels - 1];
    final n = _linesFor(level);
    return n * (n - 1) ~/ 2;
  }

  static Puzzle generate(int level, Random rng) => isMesh(level)
      ? Puzzle.generateMesh(
          dots(level),
          rng,
          dropRatio: tierOf(level) == Tier.mesh ? 0.2 : 0,
        )
      : Puzzle.generate(_linesFor(level), rng);

  /// First-time time limit, before the player has any solve times here.
  static Duration estimate(int level) {
    final perDot = switch (tierOf(level)) {
      Tier.lines => 2,
      Tier.mesh => 5,
      _ => 6,
    };
    final seconds = dots(level) * perDot;
    return Duration(seconds: max(20, (seconds / 10).ceil() * 10));
  }

  /// The time limit: the average of the recent solve times minus 10%, so it
  /// tightens as the player gets faster. [estimate] until there are any.
  static Duration limit(int level, List<Duration> recent) {
    if (recent.isEmpty) return estimate(level);
    final avgMs =
        recent.fold(0, (sum, d) => sum + d.inMilliseconds) / recent.length;
    return Duration(seconds: max(5, (avgMs * 0.9 / 1000).round()));
  }
}
