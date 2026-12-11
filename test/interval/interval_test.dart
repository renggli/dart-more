import 'package:checks/checks.dart';
import 'package:more/collection.dart';
import 'package:more/interval.dart';
import 'package:test/scaffolding.dart';

import 'test_utils.dart';

void main() {
  final interval0to7 = Interval<num>(0, 7);
  final interval8to9 = Interval<num>(8, 9);
  final interval1to3 = Interval<num>(1, 3);
  final interval3to6 = Interval<num>(3, 6);
  final interval2to4 = Interval<num>(2, 4);
  final interval5to5 = Interval<num>(5, 5);
  final intervals = [
    interval0to7,
    interval8to9,
    interval1to3,
    interval3to6,
    interval2to4,
    interval5to5,
  ];
  test('constructor', () {
    check(Interval(1, 1)).equals(Interval(1));
    check(Interval(1, 2)).equals(Interval(1, 2));
    check(Interval<int>(1, 2)).equals(Interval(1, 2));
    check(() => Interval(2, 1)).throws<ArgumentError>();
    check(() => Interval<num>(double.nan, 1)).throws<ArgumentError>();
    check(() => Interval<num>(1, double.nan)).throws<ArgumentError>();
    check(() => Interval<num>(double.nan)).throws<ArgumentError>();
  });
  test('lower', () {
    check(interval0to7.lower).equals(0);
    check(interval8to9.lower).equals(8);
    check(interval1to3.lower).equals(1);
    check(interval3to6.lower).equals(3);
    check(interval2to4.lower).equals(2);
    check(interval5to5.lower).equals(5);
  });
  test('upper', () {
    check(interval0to7.upper).equals(7);
    check(interval8to9.upper).equals(9);
    check(interval1to3.upper).equals(3);
    check(interval3to6.upper).equals(6);
    check(interval2to4.upper).equals(4);
    check(interval5to5.upper).equals(5);
  });
  test('isSingle', () {
    check(interval0to7).isNotSingle();
    check(interval8to9).isNotSingle();
    check(interval1to3).isNotSingle();
    check(interval3to6).isNotSingle();
    check(interval2to4).isNotSingle();
    check(interval5to5).isSingle();
    check(Interval<num>(-0.0, 0.0)).isNotSingle();
  });
  test('contains', () {
    for (final interval in intervals) {
      check(interval.contains(interval.lower - 1)).isFalse;
      for (var i = interval.lower; i <= interval.upper; i++) {
        check(interval.contains(i)).isTrue;
      }
      check(interval.contains(interval.upper + 1)).isFalse;
    }
  });
  test('intersects', () {
    final intersects = [
      intervals,
      intervals,
    ].product().where((pair) => pair.first.intersects(pair.last));
    check(intersects).deepEquals([
      [interval0to7, interval0to7],
      [interval0to7, interval1to3],
      [interval0to7, interval3to6],
      [interval0to7, interval2to4],
      [interval0to7, interval5to5],
      [interval8to9, interval8to9],
      [interval1to3, interval0to7],
      [interval1to3, interval1to3],
      [interval1to3, interval3to6],
      [interval1to3, interval2to4],
      [interval3to6, interval0to7],
      [interval3to6, interval1to3],
      [interval3to6, interval3to6],
      [interval3to6, interval2to4],
      [interval3to6, interval5to5],
      [interval2to4, interval0to7],
      [interval2to4, interval1to3],
      [interval2to4, interval3to6],
      [interval2to4, interval2to4],
      [interval5to5, interval0to7],
      [interval5to5, interval3to6],
      [interval5to5, interval5to5],
    ]);
  });
  test('encloses', () {
    final encloses = [
      intervals,
      intervals,
    ].product().where((pair) => pair.first.encloses(pair.last));
    check(encloses).deepEquals([
      [interval0to7, interval0to7],
      [interval0to7, interval1to3],
      [interval0to7, interval3to6],
      [interval0to7, interval2to4],
      [interval0to7, interval5to5],
      [interval8to9, interval8to9],
      [interval1to3, interval1to3],
      [interval3to6, interval3to6],
      [interval3to6, interval5to5],
      [interval2to4, interval2to4],
      [interval5to5, interval5to5],
    ]);
  });
  test('intersection', () {
    final fixtures = [
      (a: interval0to7, b: interval0to7, r: Interval<num>(0, 7)),
      (a: interval0to7, b: interval8to9, r: null),
      (a: interval0to7, b: interval1to3, r: Interval<num>(1, 3)),
      (a: interval0to7, b: interval3to6, r: Interval<num>(3, 6)),
      (a: interval0to7, b: interval2to4, r: Interval<num>(2, 4)),
      (a: interval0to7, b: interval5to5, r: Interval<num>(5, 5)),
      (a: interval8to9, b: interval0to7, r: null),
      (a: interval8to9, b: interval8to9, r: Interval<num>(8, 9)),
      (a: interval8to9, b: interval1to3, r: null),
      (a: interval8to9, b: interval3to6, r: null),
      (a: interval8to9, b: interval2to4, r: null),
      (a: interval8to9, b: interval5to5, r: null),
      (a: interval1to3, b: interval0to7, r: Interval<num>(1, 3)),
      (a: interval1to3, b: interval8to9, r: null),
      (a: interval1to3, b: interval1to3, r: Interval<num>(1, 3)),
      (a: interval1to3, b: interval3to6, r: Interval<num>(3, 3)),
      (a: interval1to3, b: interval2to4, r: Interval<num>(2, 3)),
      (a: interval1to3, b: interval5to5, r: null),
      (a: interval3to6, b: interval0to7, r: Interval<num>(3, 6)),
      (a: interval3to6, b: interval8to9, r: null),
      (a: interval3to6, b: interval1to3, r: Interval<num>(3, 3)),
      (a: interval3to6, b: interval3to6, r: Interval<num>(3, 6)),
      (a: interval3to6, b: interval2to4, r: Interval<num>(3, 4)),
      (a: interval3to6, b: interval5to5, r: Interval<num>(5, 5)),
      (a: interval2to4, b: interval0to7, r: Interval<num>(2, 4)),
      (a: interval2to4, b: interval8to9, r: null),
      (a: interval2to4, b: interval1to3, r: Interval<num>(2, 3)),
      (a: interval2to4, b: interval3to6, r: Interval<num>(3, 4)),
      (a: interval2to4, b: interval2to4, r: Interval<num>(2, 4)),
      (a: interval2to4, b: interval5to5, r: null),
      (a: interval5to5, b: interval0to7, r: Interval<num>(5, 5)),
      (a: interval5to5, b: interval8to9, r: null),
      (a: interval5to5, b: interval1to3, r: null),
      (a: interval5to5, b: interval3to6, r: Interval<num>(5, 5)),
      (a: interval5to5, b: interval2to4, r: null),
      (a: interval5to5, b: interval5to5, r: Interval<num>(5, 5)),
    ];
    for (final (:a, :b, :r) in fixtures) {
      check(a.intersection(b)).equals(r);
      check(b.intersection(a)).equals(r);
      check(a.intersects(b)).equals(r != null);
      check(b.intersects(a)).equals(r != null);
    }
  });
  test('span', () {
    final fixtures = [
      (a: interval0to7, b: interval0to7, r: Interval<num>(0, 7)),
      (a: interval0to7, b: interval8to9, r: Interval<num>(0, 9)),
      (a: interval0to7, b: interval1to3, r: Interval<num>(0, 7)),
      (a: interval0to7, b: interval3to6, r: Interval<num>(0, 7)),
      (a: interval0to7, b: interval2to4, r: Interval<num>(0, 7)),
      (a: interval0to7, b: interval5to5, r: Interval<num>(0, 7)),
      (a: interval8to9, b: interval0to7, r: Interval<num>(0, 9)),
      (a: interval8to9, b: interval8to9, r: Interval<num>(8, 9)),
      (a: interval8to9, b: interval1to3, r: Interval<num>(1, 9)),
      (a: interval8to9, b: interval3to6, r: Interval<num>(3, 9)),
      (a: interval8to9, b: interval2to4, r: Interval<num>(2, 9)),
      (a: interval8to9, b: interval5to5, r: Interval<num>(5, 9)),
      (a: interval1to3, b: interval0to7, r: Interval<num>(0, 7)),
      (a: interval1to3, b: interval8to9, r: Interval<num>(1, 9)),
      (a: interval1to3, b: interval1to3, r: Interval<num>(1, 3)),
      (a: interval1to3, b: interval3to6, r: Interval<num>(1, 6)),
      (a: interval1to3, b: interval2to4, r: Interval<num>(1, 4)),
      (a: interval1to3, b: interval5to5, r: Interval<num>(1, 5)),
      (a: interval3to6, b: interval0to7, r: Interval<num>(0, 7)),
      (a: interval3to6, b: interval8to9, r: Interval<num>(3, 9)),
      (a: interval3to6, b: interval1to3, r: Interval<num>(1, 6)),
      (a: interval3to6, b: interval3to6, r: Interval<num>(3, 6)),
      (a: interval3to6, b: interval2to4, r: Interval<num>(2, 6)),
      (a: interval3to6, b: interval5to5, r: Interval<num>(3, 6)),
      (a: interval2to4, b: interval0to7, r: Interval<num>(0, 7)),
      (a: interval2to4, b: interval8to9, r: Interval<num>(2, 9)),
      (a: interval2to4, b: interval1to3, r: Interval<num>(1, 4)),
      (a: interval2to4, b: interval3to6, r: Interval<num>(2, 6)),
      (a: interval2to4, b: interval2to4, r: Interval<num>(2, 4)),
      (a: interval2to4, b: interval5to5, r: Interval<num>(2, 5)),
      (a: interval5to5, b: interval0to7, r: Interval<num>(0, 7)),
      (a: interval5to5, b: interval8to9, r: Interval<num>(5, 9)),
      (a: interval5to5, b: interval1to3, r: Interval<num>(1, 5)),
      (a: interval5to5, b: interval3to6, r: Interval<num>(3, 6)),
      (a: interval5to5, b: interval2to4, r: Interval<num>(2, 5)),
      (a: interval5to5, b: interval5to5, r: Interval<num>(5, 5)),
    ];
    for (final (:a, :b, :r) in fixtures) {
      check(a.span(b)).equals(r);
      check(b.span(a)).equals(r);
    }
  });
  test('union', () {
    for (final (a, b) in [
      intervals,
      intervals,
    ].product().map((pair) => (pair.first, pair.last))) {
      final expected = a.intersects(b)
          ? [a.span(b)]
          : (a.lower < b.lower ? [a, b] : [b, a]);
      check(a.union(b)).deepEquals(expected);
      check(b.union(a)).deepEquals(expected);
      check(a.union(b)).deepEquals([a, b].unionAll());
    }

    bool intAdjacent(Interval<int> lower, Interval<int> upper) =>
        lower.upper + 1 == upper.lower;

    // Disjoint adjacent intervals merge symmetrically
    check(Interval(1, 3).union(Interval(4, 6), adjacent: intAdjacent))
        .deepEquals([Interval(1, 6)]);
    check(Interval(4, 6).union(Interval(1, 3), adjacent: intAdjacent))
        .deepEquals([Interval(1, 6)]);

    // Disjoint non-adjacent intervals remain sorted
    check(Interval(5, 7).union(Interval(1, 3), adjacent: intAdjacent))
        .deepEquals([Interval(1, 3), Interval(5, 7)]);

    // Intersecting intervals still merge even with exact-adjacency predicate
    check(Interval(1, 4).union(Interval(3, 6), adjacent: intAdjacent))
        .deepEquals([Interval(1, 6)]);
    check(Interval(1, 3).union(Interval(3, 6), adjacent: intAdjacent))
        .deepEquals([Interval(1, 6)]);

    // DateTime tolerance
    final d1 = DateTime.utc(2026, 1, 1);
    final d2 = DateTime.utc(2026, 1, 3);
    final d3 = DateTime.utc(2026, 1, 4);
    final d4 = DateTime.utc(2026, 1, 6);
    check(
      Interval(d3, d4).union(
        Interval(d1, d2),
        adjacent: (a, b) =>
            b.lower.difference(a.upper) <= const Duration(days: 1),
      ),
    ).deepEquals([Interval(d1, d4)]);
  });
  test('gap', () {
    for (final (a, b) in [
      intervals,
      intervals,
    ].product().map((pair) => (pair.first, pair.last))) {
      final expected = a.intersects(b)
          ? null
          : (a.upper < b.lower
                ? Interval<num>(a.upper, b.lower)
                : Interval<num>(b.upper, a.lower));
      check(a.gap(b)).equals(expected);
      check(b.gap(a)).equals(expected);
      check([a, b].gaps()).deepEquals([?expected]);
    }

    // Single-point and touching boundaries
    check(Interval(5).gap(Interval(1))).equals(Interval(1, 5));
    check(Interval(1, 3).gap(Interval(3, 5))).isNull;

    bool intAdjacent(Interval<int> lower, Interval<int> upper) =>
        lower.upper + 1 == upper.lower;

    // Adjacent predicate suppresses gap symmetrically
    check(Interval(1, 3).gap(Interval(4, 6), adjacent: intAdjacent)).isNull;
    check(Interval(4, 6).gap(Interval(1, 3), adjacent: intAdjacent)).isNull;
    check(Interval(5, 7).gap(Interval(1, 3), adjacent: intAdjacent))
        .equals(Interval(3, 5));
  });
  test('difference', () {
    // Disjoint: returns [this]
    check(Interval(1, 3).difference(Interval(5, 7)))
        .deepEquals([Interval(1, 3)]);
    check(Interval(5, 7).difference(Interval(1, 3)))
        .deepEquals([Interval(5, 7)]);

    // Enclosed: returns empty list
    check(Interval(2, 4).difference(Interval(1, 5))).isEmpty;
    check(Interval(2, 4).difference(Interval(2, 4))).isEmpty;

    // Right overlap: returns left remaining
    check(Interval(1, 5).difference(Interval(3, 7)))
        .deepEquals([Interval(1, 3)]);

    // Left overlap: returns right remaining
    check(Interval(3, 7).difference(Interval(1, 5)))
        .deepEquals([Interval(5, 7)]);

    // Split in the middle: returns two intervals
    check(Interval(1, 10).difference(Interval(4, 6)))
        .deepEquals([Interval(1, 4), Interval(6, 10)]);

    // Single interior point: returns two closed intervals sharing the boundary
    check(Interval(1, 5).difference(Interval(3)))
        .deepEquals([Interval(1, 3), Interval(3, 5)]);

    // Single point overlap at boundary
    check(Interval(1, 5).difference(Interval(5, 7)))
        .deepEquals([Interval(1, 5)]);
    check(Interval(5, 7).difference(Interval(1, 5)))
        .deepEquals([Interval(5, 7)]);
  });
  test('equals', () {
    for (var i = 0; i < intervals.length; i++) {
      for (var j = 0; j < intervals.length; j++) {
        check(intervals[i] == intervals[j]).equals(i == j);
      }
    }
    check(Interval(1, 2)).equals(Interval(1, 2));
    check(Interval<num>(-0.0) == Interval<num>(0.0)).isFalse;
    check(Interval<num>(0.0) == Interval<num>(0)).isTrue;
  });
  test('hashCode', () {
    for (var i = 0; i < intervals.length; i++) {
      for (var j = 0; j < intervals.length; j++) {
        check(intervals[i].hashCode == intervals[j].hashCode).equals(i == j);
      }
    }
    check(Interval(1, 2).hashCode).equals(Interval(1, 2).hashCode);
  });
  test('toString', () {
    check(interval0to7.toString()).equals('0..7');
    check(interval8to9.toString()).equals('8..9');
    check(interval1to3.toString()).equals('1..3');
    check(interval3to6.toString()).equals('3..6');
    check(interval2to4.toString()).equals('2..4');
    check(interval5to5.toString()).equals('5..5');
  });
}
