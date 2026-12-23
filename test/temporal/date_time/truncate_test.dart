import 'package:checks/checks.dart';
import 'package:more/temporal.dart';
import 'package:test/scaffolding.dart';

void main() {
  group('truncate', () {
    final date = DateTime(1980, DateTime.june, 11, 12, 34, 56, 78, 90);
    test('millennium', () {
      final truncated = date.truncateTo(TimeUnit.millennium);
      check(truncated).equals(DateTime(1000));
    });
    test('century', () {
      final truncated = date.truncateTo(TimeUnit.century);
      check(truncated).equals(DateTime(1900));
    });
    test('decade', () {
      final truncated = date.truncateTo(TimeUnit.decade);
      check(truncated).equals(DateTime(1980));
    });
    test('year', () {
      final truncated = date.truncateTo(TimeUnit.year);
      check(truncated).equals(DateTime(1980));
    });
    test('quarter', () {
      final truncated = date.truncateTo(TimeUnit.quarter);
      check(truncated).equals(DateTime(1980, DateTime.april));
    });
    test('month', () {
      final truncated = date.truncateTo(TimeUnit.month);
      check(truncated).equals(DateTime(1980, DateTime.june));
    });
    test('week', () {
      final truncated = date.truncateTo(TimeUnit.week);
      check(truncated).equals(DateTime(1980, DateTime.june, 9));
    });
    test('week (custom start of the week)', () {
      for (
        var weekday = DateTime.monday;
        weekday <= DateTime.sunday;
        weekday++
      ) {
        final truncated = date.truncateTo(TimeUnit.week, startWeekday: weekday);
        check(truncated.isBefore(date)).isTrue;
        check(truncated.weekday).equals(weekday);
      }
    });
    test('day', () {
      final truncated = date.truncateTo(TimeUnit.day);
      check(truncated).equals(DateTime(1980, DateTime.june, 11));
    });
    test('hour', () {
      final truncated = date.truncateTo(TimeUnit.hour);
      check(truncated).equals(DateTime(1980, DateTime.june, 11, 12));
    });
    test('hour repeated by a DST change', () {
      // In Europe/London 01:30 UTC is the second time the clock shows 01:30.
      final date = DateTime.utc(2026, 10, 25, 1, 30).toLocal();
      final truncated = date.truncateTo(TimeUnit.hour);
      check(date.difference(truncated)).equals(Duration(minutes: date.minute));
    });
    test('minute', () {
      final truncated = date.truncateTo(TimeUnit.minute);
      check(truncated).equals(DateTime(1980, DateTime.june, 11, 12, 34));
    });
    test('second', () {
      final truncated = date.truncateTo(TimeUnit.second);
      check(truncated).equals(DateTime(1980, DateTime.june, 11, 12, 34, 56));
    });
    test('millisecond', () {
      final truncated = date.truncateTo(TimeUnit.millisecond);
      check(truncated)
          .equals(DateTime(1980, DateTime.june, 11, 12, 34, 56, 78));
    });
    test('microsecond', () {
      final truncated = date.truncateTo(TimeUnit.microsecond);
      check(truncated)
          .equals(DateTime(1980, DateTime.june, 11, 12, 34, 56, 78, 90));
    });
    test('invalid start weekday', () {
      check(
        () => date.truncateTo(TimeUnit.week, startWeekday: DateTime.monday - 1),
      ).throws<ArgumentError>();
      check(
        () => date.truncateTo(TimeUnit.week, startWeekday: DateTime.sunday + 1),
      ).throws<ArgumentError>();
    });
    test('isUtc preserved', () {
      final utcDate = DateTime.utc(1980, 6, 11, 12, 34, 56, 78, 90);
      for (final unit in TimeUnit.values) {
        final truncated = utcDate.truncateTo(unit);
        check(truncated.isUtc).isTrue;
      }
    });
    test('negative years', () {
      final bcDate = DateTime(-15, 6, 11);
      check(bcDate.truncateTo(TimeUnit.decade)).equals(DateTime(-20));
      check(bcDate.truncateTo(TimeUnit.century)).equals(DateTime(-100));
      check(bcDate.truncateTo(TimeUnit.millennium)).equals(DateTime(-1000));

      final exactDecade = DateTime(-20, 6, 11);
      check(exactDecade.truncateTo(TimeUnit.decade)).equals(DateTime(-20));
    });
  });
}
