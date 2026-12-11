import 'package:checks/checks.dart';
import 'package:more/collection.dart';
import 'package:more/interval.dart';
import 'package:test/scaffolding.dart';

bool _intAdjacent(Interval<int> lower, Interval<int> upper) =>
    lower.upper + 1 == upper.lower;

void main() {
  group('unionAll', () {
    test('empty', () {
      check(<Interval<int>>[].unionAll()).isEmpty;
      check(<Interval<int>>[].unionAll(adjacent: _intAdjacent)).isEmpty;
    });
    test('single', () {
      check([Interval(1, 5)].unionAll()).deepEquals([Interval(1, 5)]);
      check([Interval(3)].unionAll()).deepEquals([Interval(3)]);
    });
    test('disjoint and sorted', () {
      final intervals = [Interval(1, 2), Interval(4, 5), Interval(7, 9)];
      check(intervals.unionAll()).deepEquals(intervals);
    });
    test('unsorted disjoint', () {
      final intervals = [Interval(7, 9), Interval(1, 2), Interval(4, 5)];
      check(intervals.unionAll())
          .deepEquals([Interval(1, 2), Interval(4, 5), Interval(7, 9)]);
    });
    test('overlapping and unsorted', () {
      final intervals = [
        Interval(5, 8),
        Interval(1, 3),
        Interval(2, 6),
        Interval(10, 12),
        Interval(11, 15),
      ];
      check(intervals.unionAll())
          .deepEquals([Interval(1, 8), Interval(10, 15)]);
    });
    test('touching boundaries', () {
      check([Interval(3, 6), Interval(1, 3), Interval(6, 8)].unionAll())
          .deepEquals([Interval(1, 8)]);
    });
    test('nested intervals', () {
      check(
        [
          Interval(1, 10),
          Interval(2, 4),
          Interval(1, 5),
          Interval(6, 10),
          Interval(3),
        ].unionAll(),
      ).deepEquals([Interval(1, 10)]);
    });
    test('duplicates and single-point intervals', () {
      check([Interval(3), Interval(1), Interval(3), Interval(1, 3)].unionAll())
          .deepEquals([Interval(1, 3)]);
      check([Interval(2), Interval(1), Interval(2)].unionAll())
          .deepEquals([Interval(1), Interval(2)]);
    });
    test('negative numbers and signed zero', () {
      check([Interval(-10, -5), Interval(-6, -2), Interval(-2, 3)].unionAll())
          .deepEquals([Interval(-10, 3)]);
      check([Interval<num>(-0.0, 0.0), Interval<num>(0.0, 2.0)].unionAll())
          .deepEquals([Interval<num>(-0.0, 2.0)]);
    });
    test('does not mutate input list and accepts lazy iterable', () {
      final original = [Interval(5, 7), Interval(1, 3)];
      final merged = original.unionAll();
      check(original).deepEquals([Interval(5, 7), Interval(1, 3)]);
      check(merged).deepEquals([Interval(1, 3), Interval(5, 7)]);

      final lazy = [1, 5, 2].map((n) => Interval(n, n + 2));
      check(lazy.unionAll()).deepEquals([Interval(1, 4), Interval(5, 7)]);
      check(lazy.unionAll(adjacent: _intAdjacent)).deepEquals([Interval(1, 7)]);
    });
    test('idempotent', () {
      final intervals = [
        Interval(5, 8),
        Interval(1, 2),
        Interval(3, 6),
        Interval(10, 12),
      ];
      final once = intervals.unionAll();
      check(once.unionAll()).deepEquals(once);
    });
    test('DateTime and String', () {
      final d1 = DateTime.utc(2026, 1, 1);
      final d2 = DateTime.utc(2026, 1, 5);
      final d3 = DateTime.utc(2026, 1, 3);
      final d4 = DateTime.utc(2026, 1, 10);
      check([Interval(d3, d4), Interval(d1, d2)].unionAll())
          .deepEquals([Interval(d1, d4)]);

      check(
        [Interval('d', 'f'), Interval('a', 'c'), Interval('b', 'e')].unionAll(),
      ).deepEquals([Interval('a', 'f')]);
    });
    group('adjacent', () {
      test('discrete integers', () {
        check([Interval(1, 3), Interval(4, 6)].unionAll())
            .deepEquals([Interval(1, 3), Interval(4, 6)]);
        check([Interval(1, 3), Interval(4, 6)].unionAll(adjacent: _intAdjacent))
            .deepEquals([Interval(1, 6)]);
      });
      test('transitive chains and nested intervals', () {
        check(
          [
            Interval(5, 6),
            Interval(1, 2),
            Interval(3, 4),
            Interval(8, 9),
          ].unionAll(adjacent: _intAdjacent),
        ).deepEquals([Interval(1, 6), Interval(8, 9)]);

        check(
          [
            Interval(1, 5),
            Interval(2, 3),
            Interval(6, 7),
          ].unionAll(adjacent: _intAdjacent),
        ).deepEquals([Interval(1, 7)]);
      });
      test('single points and overlapping intervals', () {
        check(
          [
            Interval(3),
            Interval(1),
            Interval(2),
          ].unionAll(adjacent: _intAdjacent),
        ).deepEquals([Interval(1, 3)]);
        check([Interval(1, 4), Interval(3, 6)].unionAll(adjacent: _intAdjacent))
            .deepEquals([Interval(1, 6)]);
      });
      test('DateTime and double tolerance', () {
        final d1 = DateTime.utc(2026, 1, 1);
        final d2 = DateTime.utc(2026, 1, 3);
        final d3 = DateTime.utc(2026, 1, 4);
        final d4 = DateTime.utc(2026, 1, 6);
        check(
          [Interval(d1, d2), Interval(d3, d4)].unionAll(
            adjacent: (a, b) =>
                b.lower.difference(a.upper) <= const Duration(days: 1),
          ),
        ).deepEquals([Interval(d1, d4)]);

        check(
          [
            Interval<double>(1.0, 2.0),
            Interval<double>(2.0 + 1e-10, 3.0),
          ].unionAll(adjacent: (a, b) => b.lower - a.upper <= 1e-9),
        ).deepEquals([Interval<double>(1.0, 3.0)]);
      });
      test('pairwise consistency with Interval.union', () {
        final pairs = [
          Interval(1, 3),
          Interval(4, 6),
          Interval(8, 10),
          Interval(2, 5),
        ];
        for (final (a, b) in [
          pairs,
          pairs,
        ].product().map((p) => (p[0], p[1]))) {
          check([a, b].unionAll(adjacent: _intAdjacent))
              .deepEquals(a.union(b, adjacent: _intAdjacent));
        }
      });
    });
  });

  group('intersectionAll', () {
    test('empty', () {
      check(<Interval<int>>[].intersectionAll()).isNull;
    });
    test('single', () {
      check([Interval(1, 5)].intersectionAll()).equals(Interval(1, 5));
      check([Interval(3)].intersectionAll()).equals(Interval(3));
    });
    test('overlapping and unsorted', () {
      check([Interval(1, 6), Interval(3, 8), Interval(2, 5)].intersectionAll())
          .equals(Interval(3, 5));
      check([Interval(2, 10), Interval(0, 5), Interval(4, 7)].intersectionAll())
          .equals(Interval(4, 5));
    });
    test('touching at single point', () {
      check([Interval(1, 3), Interval(3, 5), Interval(2, 4)].intersectionAll())
          .equals(Interval(3));
    });
    test('nested and duplicate intervals', () {
      check(
        [
          Interval(1, 10),
          Interval(3, 7),
          Interval(3, 7),
          Interval(2, 8),
        ].intersectionAll(),
      ).equals(Interval(3, 7));
    });
    test('disjoint', () {
      check([Interval(1, 3), Interval(4, 5)].intersectionAll()).isNull;
      check([Interval(1, 5), Interval(3, 7), Interval(6, 9)].intersectionAll())
          .isNull;
    });
    test('negative numbers, signed zero, and lazy iterable', () {
      check(
        [
          Interval(-10, -2),
          Interval(-5, 0),
          Interval(-8, -3),
        ].intersectionAll(),
      ).equals(Interval(-5, -3));
      check(
        [Interval<num>(-0.0, 1.0), Interval<num>(0.0, 2.0)].intersectionAll(),
      ).equals(Interval<num>(0.0, 1.0));
      check([1, 2, 3].map((n) => Interval(n, n + 4)).intersectionAll())
          .equals(Interval(3, 5));
    });
    test('DateTime and String', () {
      final d1 = DateTime.utc(2026, 1, 1);
      final d2 = DateTime.utc(2026, 1, 3);
      final d3 = DateTime.utc(2026, 1, 5);
      final d4 = DateTime.utc(2026, 1, 8);
      check([Interval(d1, d3), Interval(d2, d4)].intersectionAll())
          .equals(Interval(d2, d3));
      check([Interval('a', 'e'), Interval('c', 'z')].intersectionAll())
          .equals(Interval('c', 'e'));
    });
  });

  group('spanAll', () {
    test('empty', () {
      check(<Interval<int>>[].spanAll()).isNull;
    });
    test('single', () {
      check([Interval(2, 5)].spanAll()).equals(Interval(2, 5));
      check([Interval(4)].spanAll()).equals(Interval(4));
    });
    test('overlapping, disjoint, unsorted, nested', () {
      check([Interval(5, 7), Interval(1, 2), Interval(3, 4)].spanAll())
          .equals(Interval(1, 7));
      check([Interval(2, 4), Interval(1, 10), Interval(3, 6)].spanAll())
          .equals(Interval(1, 10));
    });
    test('negative numbers, signed zero, and lazy iterable', () {
      check([Interval(-10, -8), Interval(5, 7), Interval(-1, 2)].spanAll())
          .equals(Interval(-10, 7));
      check([Interval<num>(0.0, 1.0), Interval<num>(-2.0, -0.0)].spanAll())
          .equals(Interval<num>(-2.0, 1.0));
      check([4, 1, 3].map((n) => Interval(n, n + 2)).spanAll())
          .equals(Interval(1, 6));
    });
    test('DateTime and String', () {
      final d1 = DateTime.utc(2026, 1, 1);
      final d2 = DateTime.utc(2026, 1, 3);
      final d3 = DateTime.utc(2026, 1, 10);
      final d4 = DateTime.utc(2026, 1, 12);
      check([Interval(d3, d4), Interval(d1, d2)].spanAll())
          .equals(Interval(d1, d4));
      check([Interval('x', 'z'), Interval('a', 'c')].spanAll())
          .equals(Interval('a', 'z'));
    });
  });

  group('gaps', () {
    test('empty and single', () {
      check(<Interval<int>>[].gaps()).isEmpty;
      check([Interval(1, 5)].gaps()).isEmpty;
    });
    test('no gaps when overlapping or touching', () {
      check([Interval(1, 4), Interval(3, 6)].gaps()).isEmpty;
      check([Interval(1, 3), Interval(3, 5)].gaps()).isEmpty;
    });
    test('disjoint and unsorted with overlaps', () {
      check([Interval(1, 3), Interval(5, 7), Interval(2, 4)].gaps())
          .deepEquals([Interval(4, 5)]);
      check(
        [
          Interval(10, 12),
          Interval(1, 3),
          Interval(6, 8),
          Interval(7, 9),
        ].gaps(),
      ).deepEquals([Interval(3, 6), Interval(9, 10)]);
    });
    test('single-point intervals and negative numbers', () {
      check([Interval(5), Interval(1), Interval(3)].gaps())
          .deepEquals([Interval(1, 3), Interval(3, 5)]);
      check([Interval(-10, -6), Interval(-3, -1)].gaps())
          .deepEquals([Interval(-6, -3)]);
    });
    test('adjacent predicate', () {
      check([Interval(1, 3), Interval(4, 6)].gaps(adjacent: _intAdjacent))
          .isEmpty;
      check(
        [
          Interval(1, 3),
          Interval(4, 5),
          Interval(8, 10),
        ].gaps(adjacent: _intAdjacent),
      ).deepEquals([Interval(5, 8)]);
      check([Interval(1, 3), Interval(4, 6)].gaps(adjacent: _intAdjacent))
          .deepEquals([
            ?Interval(1, 3).gap(Interval(4, 6), adjacent: _intAdjacent),
          ]);
      check([Interval(1, 3), Interval(6, 8)].gaps(adjacent: _intAdjacent))
          .deepEquals([
            ?Interval(1, 3).gap(Interval(6, 8), adjacent: _intAdjacent),
          ]);
    });
    test('DateTime and partition invariant', () {
      final d1 = DateTime.utc(2026, 1, 1);
      final d2 = DateTime.utc(2026, 1, 3);
      final d3 = DateTime.utc(2026, 1, 6);
      final d4 = DateTime.utc(2026, 1, 8);
      check([Interval(d1, d2), Interval(d3, d4)].gaps())
          .deepEquals([Interval(d2, d3)]);

      final intervals = [
        Interval(12, 15),
        Interval(1, 3),
        Interval(2, 4),
        Interval(7, 9),
      ];
      check([...intervals.unionAll(), ...intervals.gaps()].unionAll())
          .deepEquals([intervals.spanAll()]);
    });
  });

  group('differenceAll', () {
    test('empty inputs', () {
      check(<Interval<int>>[].differenceAll([Interval(1, 5)])).isEmpty;
      check(<Interval<int>>[].differenceAll([])).isEmpty;
      check([Interval(5, 7), Interval(1, 3), Interval(2, 4)].differenceAll([]))
          .deepEquals([Interval(1, 4), Interval(5, 7)]);
    });
    test('disjoint cuts', () {
      final base = [Interval(2, 4), Interval(8, 10)];
      check(base.differenceAll([Interval(0, 1)])).deepEquals(base);
      check(base.differenceAll([Interval(11, 12)])).deepEquals(base);
      check(base.differenceAll([Interval(5, 7)])).deepEquals(base);
      check(
        base.differenceAll([Interval(0, 1), Interval(5, 7), Interval(11, 15)]),
      ).deepEquals(base);
    });
    test('enclosing and exact match', () {
      check([Interval(2, 4)].differenceAll([Interval(1, 5)])).isEmpty;
      check([Interval(2, 4)].differenceAll([Interval(2, 4)])).isEmpty;
      check([Interval(1, 3), Interval(5, 7)].differenceAll([Interval(0, 10)]))
          .isEmpty;
    });
    test('partial overlaps and splitting', () {
      check([Interval(1, 5)].differenceAll([Interval(3, 7)]))
          .deepEquals([Interval(1, 3)]);
      check([Interval(3, 7)].differenceAll([Interval(1, 5)]))
          .deepEquals([Interval(5, 7)]);
      check([Interval(0, 10)].differenceAll([Interval(2, 4), Interval(7, 8)]))
          .deepEquals([Interval(0, 2), Interval(4, 7), Interval(8, 10)]);
    });
    test('wide cut across multiple intervals', () {
      check(
        [
          Interval(1, 3),
          Interval(5, 7),
          Interval(9, 11),
        ].differenceAll([Interval(2, 10)]),
      ).deepEquals([Interval(1, 2), Interval(10, 11)]);
      check(
        [
          Interval(1, 2),
          Interval(4, 5),
          Interval(7, 8),
          Interval(10, 12),
        ].differenceAll([Interval(3, 9)]),
      ).deepEquals([Interval(1, 2), Interval(10, 12)]);
    });
    test('single-point and touching boundaries', () {
      check([Interval(1, 5)].differenceAll([Interval(3)]))
          .deepEquals([Interval(1, 3), Interval(3, 5)]);
      check([Interval(1, 5)].differenceAll([Interval(1)]))
          .deepEquals([Interval(1, 5)]);
      check([Interval(1, 5)].differenceAll([Interval(5)]))
          .deepEquals([Interval(1, 5)]);
      check([Interval(1, 5)].differenceAll([Interval(5, 7)]))
          .deepEquals([Interval(1, 5)]);
      check([Interval(5, 7)].differenceAll([Interval(1, 5)]))
          .deepEquals([Interval(5, 7)]);
      check([Interval(3)].differenceAll([Interval(1, 5)])).isEmpty;
      check([Interval(3)].differenceAll([Interval(3)])).isEmpty;
      check([Interval(3)].differenceAll([Interval(3, 5)])).isEmpty;
      check([Interval(3)].differenceAll([Interval(1, 3)])).isEmpty;
      check([Interval(3)].differenceAll([Interval(4, 5)]))
          .deepEquals([Interval(3)]);
    });
    test('unsorted overlapping inputs on both sides', () {
      check(
        [
          Interval(4, 10),
          Interval(0, 5),
        ].differenceAll([Interval(7, 9), Interval(2, 4), Interval(3, 6)]),
      ).deepEquals([Interval(0, 2), Interval(6, 7), Interval(9, 10)]);
    });
    test('adjacent predicate', () {
      check(
        [Interval(1, 3), Interval(4, 6)].differenceAll([
          Interval(2, 3),
          Interval(4, 5),
        ], adjacent: _intAdjacent),
      ).deepEquals([Interval(1, 2), Interval(5, 6)]);
    });
    test('DateTime and consistency with Interval.difference', () {
      final d1 = DateTime.utc(2026, 1, 1);
      final d2 = DateTime.utc(2026, 1, 3);
      final d3 = DateTime.utc(2026, 1, 6);
      final d4 = DateTime.utc(2026, 1, 10);
      check([Interval(d1, d4)].differenceAll([Interval(d2, d3)]))
          .deepEquals([Interval(d1, d2), Interval(d3, d4)]);

      final fixtures = [
        Interval<num>(0, 7),
        Interval<num>(8, 9),
        Interval<num>(1, 3),
        Interval<num>(3, 6),
        Interval<num>(2, 4),
        Interval<num>(5, 5),
      ];
      for (final (a, b) in [
        fixtures,
        fixtures,
      ].product().map((p) => (p[0], p[1]))) {
        check([a].differenceAll([b])).deepEquals(a.difference(b));
      }
    });
  });
}
