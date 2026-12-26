import 'package:checks/checks.dart';
import 'package:more/temporal.dart';
import 'package:test/scaffolding.dart';

void main() {
  group('periodical', () {
    final date = DateTime(1980, DateTime.june, 11, 12, 34, 56, 78, 90);
    test('millennium', () {
      final iterable = date.periodical(TimeUnit.millennium);
      check(iterable.take(3)).deepEquals([
        DateTime(1980, DateTime.june, 11, 12, 34, 56, 78, 90),
        DateTime(2980, DateTime.june, 11, 12, 34, 56, 78, 90),
        DateTime(3980, DateTime.june, 11, 12, 34, 56, 78, 90),
      ]);
    });
    test('century', () {
      final iterable = date.periodical(TimeUnit.century);
      check(iterable.take(3)).deepEquals([
        DateTime(1980, DateTime.june, 11, 12, 34, 56, 78, 90),
        DateTime(2080, DateTime.june, 11, 12, 34, 56, 78, 90),
        DateTime(2180, DateTime.june, 11, 12, 34, 56, 78, 90),
      ]);
    });
    test('decade', () {
      final iterable = date.periodical(TimeUnit.decade);
      check(iterable.take(3)).deepEquals([
        DateTime(1980, DateTime.june, 11, 12, 34, 56, 78, 90),
        DateTime(1990, DateTime.june, 11, 12, 34, 56, 78, 90),
        DateTime(2000, DateTime.june, 11, 12, 34, 56, 78, 90),
      ]);
    });
    test('year', () {
      final iterable = date.periodical(TimeUnit.year);
      check(iterable.take(3)).deepEquals([
        DateTime(1980, DateTime.june, 11, 12, 34, 56, 78, 90),
        DateTime(1981, DateTime.june, 11, 12, 34, 56, 78, 90),
        DateTime(1982, DateTime.june, 11, 12, 34, 56, 78, 90),
      ]);
    });
    test('quarter', () {
      final iterable = date.periodical(TimeUnit.quarter);
      check(iterable.take(3)).deepEquals([
        DateTime(1980, DateTime.june, 11, 12, 34, 56, 78, 90),
        DateTime(1980, DateTime.september, 11, 12, 34, 56, 78, 90),
        DateTime(1980, DateTime.december, 11, 12, 34, 56, 78, 90),
      ]);
    });
    test('month', () {
      final iterable = date.periodical(TimeUnit.month);
      check(iterable.take(3)).deepEquals([
        DateTime(1980, DateTime.june, 11, 12, 34, 56, 78, 90),
        DateTime(1980, DateTime.july, 11, 12, 34, 56, 78, 90),
        DateTime(1980, DateTime.august, 11, 12, 34, 56, 78, 90),
      ]);
    });
    test('month end does not permanently drift to early days of month', () {
      final start = DateTime(2024, DateTime.january, 31);
      final list = start.periodical(TimeUnit.month).take(5).toList();
      // Month 0: Jan 31
      // Month 1: Feb 31 -> March 2
      // Month 2: March 31
      // Month 3: April 31 -> May 1
      // Month 4: May 31
      check(list[0]).equals(DateTime(2024, DateTime.january, 31));
      check(list[1]).equals(DateTime(2024, DateTime.march, 2));
      check(list[2]).equals(DateTime(2024, DateTime.march, 31));
      check(list[3]).equals(DateTime(2024, DateTime.may, 1));
      check(list[4]).equals(DateTime(2024, DateTime.may, 31));
    });
    test('week', () {
      final iterable = date.periodical(TimeUnit.week);
      check(iterable.take(3)).deepEquals([
        DateTime(1980, DateTime.june, 11, 12, 34, 56, 78, 90),
        DateTime(1980, DateTime.june, 18, 12, 34, 56, 78, 90),
        DateTime(1980, DateTime.june, 25, 12, 34, 56, 78, 90),
      ]);
    });
    test('day', () {
      final iterable = date.periodical(TimeUnit.day);
      check(iterable.take(3)).deepEquals([
        DateTime(1980, DateTime.june, 11, 12, 34, 56, 78, 90),
        DateTime(1980, DateTime.june, 12, 12, 34, 56, 78, 90),
        DateTime(1980, DateTime.june, 13, 12, 34, 56, 78, 90),
      ]);
    });
    test('hour', () {
      final iterable = date.periodical(TimeUnit.hour);
      check(iterable.take(3)).deepEquals([
        DateTime(1980, DateTime.june, 11, 12, 34, 56, 78, 90),
        DateTime(1980, DateTime.june, 11, 13, 34, 56, 78, 90),
        DateTime(1980, DateTime.june, 11, 14, 34, 56, 78, 90),
      ]);
    });
    test('minute', () {
      final iterable = date.periodical(TimeUnit.minute);
      check(iterable.take(3)).deepEquals([
        DateTime(1980, DateTime.june, 11, 12, 34, 56, 78, 90),
        DateTime(1980, DateTime.june, 11, 12, 35, 56, 78, 90),
        DateTime(1980, DateTime.june, 11, 12, 36, 56, 78, 90),
      ]);
    });
    test('second', () {
      final iterable = date.periodical(TimeUnit.second);
      check(iterable.take(3)).deepEquals([
        DateTime(1980, DateTime.june, 11, 12, 34, 56, 78, 90),
        DateTime(1980, DateTime.june, 11, 12, 34, 57, 78, 90),
        DateTime(1980, DateTime.june, 11, 12, 34, 58, 78, 90),
      ]);
    });
    test('millisecond', () {
      final iterable = date.periodical(TimeUnit.millisecond);
      check(iterable.take(3)).deepEquals([
        DateTime(1980, DateTime.june, 11, 12, 34, 56, 78, 90),
        DateTime(1980, DateTime.june, 11, 12, 34, 56, 79, 90),
        DateTime(1980, DateTime.june, 11, 12, 34, 56, 80, 90),
      ]);
    });
    test('microsecond', () {
      final iterable = date.periodical(TimeUnit.microsecond);
      check(iterable.take(3)).deepEquals([
        DateTime(1980, DateTime.june, 11, 12, 34, 56, 78, 90),
        DateTime(1980, DateTime.june, 11, 12, 34, 56, 78, 91),
        DateTime(1980, DateTime.june, 11, 12, 34, 56, 78, 92),
      ]);
    });
    test('negative step and custom step', () {
      check(date.periodical(TimeUnit.day, step: -2).take(3)).deepEquals([
        DateTime(1980, DateTime.june, 11, 12, 34, 56, 78, 90),
        DateTime(1980, DateTime.june, 9, 12, 34, 56, 78, 90),
        DateTime(1980, DateTime.june, 7, 12, 34, 56, 78, 90),
      ]);
      check(date.periodical(TimeUnit.hour, step: -1).take(3)).deepEquals([
        DateTime(1980, DateTime.june, 11, 12, 34, 56, 78, 90),
        DateTime(1980, DateTime.june, 11, 11, 34, 56, 78, 90),
        DateTime(1980, DateTime.june, 11, 10, 34, 56, 78, 90),
      ]);
      // Leap day stays aligned to Feb 29 on next leap year
      check(DateTime(2024, 2, 29).periodical(TimeUnit.year).take(5))
          .deepEquals([
            DateTime(2024, 2, 29),
            DateTime(2025, 3, 1),
            DateTime(2026, 3, 1),
            DateTime(2027, 3, 1),
            DateTime(2028, 2, 29),
          ]);
    });
    test('invalid step', () {
      check(() => date.periodical(TimeUnit.day, step: 0))
          .throws<ArgumentError>();
    });
    test('equal sub-day steps across a DST change', () {
      // In Europe/London the clock skips 01:00 to 02:00 on this day.
      final start = DateTime(2026, DateTime.march, 29);
      for (final unit in [TimeUnit.hour, TimeUnit.minute]) {
        final items = start.periodical(unit, step: 30).take(5).toList();
        final step = items[1].difference(items[0]);
        for (var i = 1; i < items.length; i++) {
          check(items[i].difference(items[i - 1])).equals(step);
        }
      }
      final hours = start.periodical(TimeUnit.hour).take(4).toList();
      check(hours.last.difference(start)).equals(const Duration(hours: 3));
    });
    test('isUtc preserved', () {
      final utcDate = DateTime.utc(1980, 6, 11, 12, 34, 56, 78, 90);
      for (final unit in TimeUnit.values) {
        final item = utcDate.periodical(unit).elementAt(1);
        check(item.isUtc).isTrue;
      }
    });
  });
}
