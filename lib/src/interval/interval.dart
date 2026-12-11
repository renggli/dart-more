import 'package:meta/meta.dart';

import '../collection/range.dart';

/// A closed interval over a continuous ordering of type [T].
///
/// Contrary to the [Range] collection, this object includes both the lower and
/// upper endpoint and provides efficient means to compute the [intersection],
/// [union], [span], [gap], and [difference] between objects.
///
/// See https://en.wikipedia.org/wiki/Interval_(mathematics).
@immutable
class Interval<T extends Comparable<Object?>> {
  /// Creates an interval between [lower] and [upper] (inclusive):
  /// `{ x ∈ T | lower <= x <= upper }`.
  ///
  /// If the [upper] argument is omitted, this interval is assumed to contain
  /// the single element [lower].
  new(T lower, [T? upper]) : this._(lower, upper ?? lower);

  new _(this.lower, this.upper) {
    if (lower case final num value when value.isNaN) {
      throw ArgumentError.value(lower, 'lower', 'Endpoint must not be NaN');
    }
    if (upper case final num value when value.isNaN) {
      throw ArgumentError.value(upper, 'upper', 'Endpoint must not be NaN');
    }
    if (lower.compareTo(upper) > 0) {
      throw ArgumentError.value(
        upper,
        'upper',
        'Invalid endpoints: $lower must be <= $upper',
      );
    }
  }

  /// The lower bound of this interval.
  final T lower;

  /// The upper bound of this interval.
  final T upper;

  /// Whether this interval consists of a single value.
  bool get isSingle => lower.compareTo(upper) == 0;

  /// Whether [value] is included in this interval.
  bool contains(T value) =>
      lower.compareTo(value) <= 0 && value.compareTo(upper) <= 0;

  /// Whether this interval and [other] overlap.
  bool intersects(Interval<T> other) =>
      lower.compareTo(other.upper) <= 0 && other.lower.compareTo(upper) <= 0;

  /// Whether this interval completely covers [other].
  bool encloses(Interval<T> other) =>
      lower.compareTo(other.lower) <= 0 && other.upper.compareTo(upper) <= 0;

  /// Returns the interval where this and [other] interval overlap. If the
  /// intervals do not intersect, return `null`.
  Interval<T>? intersection(Interval<T> other) {
    if (!intersects(other)) return null;
    final newLower = lower.compareTo(other.lower) >= 0 ? lower : other.lower;
    final newUpper = upper.compareTo(other.upper) <= 0 ? upper : other.upper;
    return Interval<T>(newLower, newUpper);
  }

  /// Returns the sorted list of one or two disjoint intervals covering the
  /// union of this and [other] interval.
  ///
  /// If the intervals intersect, or if [adjacent] is provided and returns
  /// `true` for the ordered disjoint pair `(lower, upper)`, returns a single
  /// merged interval equal to [span]. Otherwise returns both intervals sorted
  /// by [lower].
  List<Interval<T>> union(
    Interval<T> other, {
    bool Function(Interval<T> lower, Interval<T> upper)? adjacent,
  }) {
    if (intersects(other)) return [span(other)];
    final isBefore = upper.compareTo(other.lower) < 0;
    final first = isBefore ? this : other;
    final second = isBefore ? other : this;
    if (adjacent != null && adjacent(first, second)) {
      return [Interval<T>(first.lower, second.upper)];
    }
    return [first, second];
  }

  /// Returns the minimal interval (convex hull) spanning this and [other]
  /// interval.
  Interval<T> span(Interval<T> other) => Interval<T>(
    lower.compareTo(other.lower) < 0 ? lower : other.lower,
    upper.compareTo(other.upper) > 0 ? upper : other.upper,
  );

  /// Returns the closed interval representing the uncovered gap between this
  /// and [other] interval, or `null` if they intersect or satisfy [adjacent].
  ///
  /// Follows the closed-endpoint convention of [difference], so the gap between
  /// `1..3` and `5..7` is `3..5`.
  Interval<T>? gap(
    Interval<T> other, {
    bool Function(Interval<T> lower, Interval<T> upper)? adjacent,
  }) {
    if (intersects(other)) return null;
    final isBefore = upper.compareTo(other.lower) < 0;
    final first = isBefore ? this : other;
    final second = isBefore ? other : this;
    if (adjacent != null && adjacent(first, second)) return null;
    return Interval<T>(first.upper, second.lower);
  }

  /// Returns the difference of this closed interval minus [other] interval as a
  /// list of zero, one, or two closed intervals.
  ///
  /// Because all returned intervals are closed, when [other] is a single point
  /// strictly inside this interval, the two returned intervals share that
  /// boundary point.
  List<Interval<T>> difference(Interval<T> other) {
    if (!intersects(other)) {
      return [this];
    }
    final result = <Interval<T>>[];
    if (lower.compareTo(other.lower) < 0) {
      result.add(Interval<T>(lower, other.lower));
    }
    if (other.upper.compareTo(upper) < 0) {
      result.add(Interval<T>(other.upper, upper));
    }
    return result;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Interval &&
          _endpointEquals(lower, other.lower) &&
          _endpointEquals(upper, other.upper));

  @override
  int get hashCode => Object.hash(lower, upper);

  @override
  String toString() => '$lower..$upper';
}

bool _endpointEquals(Object? a, Object? b) =>
    a == b && (a is! num || b is! num || a.isNegative == b.isNegative);
