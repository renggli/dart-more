import 'interval.dart';

/// Extensions on an [Iterable] of [Interval] objects.
extension IntervalIterableExtension<T extends Comparable<Object?>>
    on Iterable<Interval<T>> {
  /// Returns the sorted list of disjoint intervals covering the union of all
  /// intervals in this iterable.
  ///
  /// Intervals are sorted by their [Interval.lower] bound and merged whenever
  /// they intersect. If [adjacent] is provided, non-intersecting consecutive
  /// intervals are also merged when `adjacent(lower, upper)` returns `true`
  /// for the ordered disjoint pair.
  ///
  /// ```dart
  /// final merged = [
  ///   Interval(5, 8),
  ///   Interval(1, 3),
  ///   Interval(2, 6),
  /// ].unionAll();
  /// // [Interval(1, 8)]
  ///
  /// final discrete = [
  ///   Interval(1, 3),
  ///   Interval(4, 6),
  /// ].unionAll(adjacent: (lower, upper) => lower.upper + 1 == upper.lower);
  /// // [Interval(1, 6)]
  /// ```
  List<Interval<T>> unionAll({
    bool Function(Interval<T> lower, Interval<T> upper)? adjacent,
  }) {
    final sorted = toList()..sort((a, b) => a.lower.compareTo(b.lower));
    final result = <Interval<T>>[];
    for (final interval in sorted) {
      if (result.isNotEmpty &&
          (result.last.intersects(interval) ||
              adjacent != null && adjacent(result.last, interval))) {
        result.last = result.last.span(interval);
      } else {
        result.add(interval);
      }
    }
    return result;
  }

  /// Returns the common intersection of all intervals in this iterable, or
  /// `null` if the iterable is empty or has no common overlap.
  ///
  /// ```dart
  /// final common = [
  ///   Interval(1, 6),
  ///   Interval(3, 8),
  ///   Interval(2, 5),
  /// ].intersectionAll();
  /// // Interval(3, 5)
  /// ```
  Interval<T>? intersectionAll() {
    Interval<T>? result;
    for (final interval in this) {
      result = result == null ? interval : result.intersection(interval);
      if (result == null) return null;
    }
    return result;
  }

  /// Returns the minimal interval (convex hull) enclosing all intervals in
  /// this iterable, or `null` if the iterable is empty.
  ///
  /// ```dart
  /// final span = [Interval(5, 7), Interval(1, 2)].spanAll();
  /// // Interval(1, 7)
  /// ```
  Interval<T>? spanAll() {
    Interval<T>? result;
    for (final interval in this) {
      result = result == null ? interval : result.span(interval);
    }
    return result;
  }

  /// Returns the sorted list of closed uncovered gaps between the intervals
  /// produced by [unionAll].
  ///
  /// Follows the closed-endpoint convention of [Interval.gap] and
  /// [Interval.difference], so a gap between `1..3` and `5..7` is returned as
  /// `3..5`. Returns an empty list if fewer than two disjoint intervals remain
  /// after merging.
  ///
  /// ```dart
  /// final missing = [
  ///   Interval(1, 3),
  ///   Interval(5, 7),
  ///   Interval(2, 4),
  /// ].gaps();
  /// // [Interval(4, 5)]
  /// ```
  List<Interval<T>> gaps({
    bool Function(Interval<T> lower, Interval<T> upper)? adjacent,
  }) {
    final merged = unionAll(adjacent: adjacent);
    return [
      for (var i = 1; i < merged.length; i++)
        Interval<T>(merged[i - 1].upper, merged[i].lower),
    ];
  }

  /// Returns the sorted list of disjoint closed intervals obtained by
  /// subtracting all intervals in [other] from this iterable.
  ///
  /// Both `this` and [other] are first coalesced via [unionAll] (forwarding
  /// [adjacent] if provided), and each cut follows the closed-endpoint
  /// convention of [Interval.difference].
  ///
  /// ```dart
  /// final remaining = [
  ///   Interval(0, 10),
  /// ].differenceAll([Interval(2, 4), Interval(7, 8)]);
  /// // [Interval(0, 2), Interval(4, 7), Interval(8, 10)]
  /// ```
  List<Interval<T>> differenceAll(
    Iterable<Interval<T>> other, {
    bool Function(Interval<T> lower, Interval<T> upper)? adjacent,
  }) {
    final left = unionAll(adjacent: adjacent);
    if (left.isEmpty) return left;
    final right = other.unionAll(adjacent: adjacent);
    if (right.isEmpty) return left;

    final result = <Interval<T>>[];
    var j = 0;
    for (final interval in left) {
      Interval<T>? current = interval;
      while (j < right.length && current != null) {
        final cut = right[j];
        if (cut.upper.compareTo(current.lower) < 0) {
          j++;
        } else if (current.upper.compareTo(cut.lower) < 0) {
          break;
        } else {
          if (current.lower.compareTo(cut.lower) < 0) {
            result.add(Interval<T>(current.lower, cut.lower));
          }
          if (cut.upper.compareTo(current.upper) < 0) {
            current = Interval<T>(cut.upper, current.upper);
            j++;
          } else {
            current = null;
          }
        }
      }
      if (current != null) {
        result.add(current);
      }
    }
    return result;
  }
}
