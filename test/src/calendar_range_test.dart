import 'package:calendar_timeline/src/calendar_range.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('single-day range has one inclusive year, month and day', () {
    final range = CalendarRange(DateTime(2024, 2, 29), DateTime(2024, 2, 29));
    expect(range.yearCount, 1);
    expect(range.monthCount, 1);
    expect(range.daysIn(range.first), [DateTime(2024, 2, 29)]);
  });

  test('first-of-year end is included', () {
    final range = CalendarRange(DateTime(2023, 12, 31), DateTime(2024));
    expect(range.yearCount, 2);
    expect(range.monthCount, 2);
    expect(range.monthAt(1), DateTime(2024));
    expect(range.daysIn(DateTime(2024)), [DateTime(2024)]);
  });

  test('leap and non-leap Februaries contain the right days', () {
    final range = CalendarRange(DateTime(2023), DateTime(2025));
    expect(range.daysIn(DateTime(2023, 2)).length, 28);
    expect(range.daysIn(DateTime(2024, 2)).length, 29);
  });

  test(
    'calendar dates stay consecutive across daylight-saving transitions',
    () {
      final range = CalendarRange(DateTime(2024), DateTime(2025));
      for (final month in [3, 10, 11]) {
        final days = range.daysIn(DateTime(2024, month));
        expect(
          days.map((day) => day.day),
          List.generate(days.length, (i) => i + 1),
        );
      }
    },
  );

  test(
    'range arithmetic indexes months without materializing a long range',
    () {
      final range = CalendarRange(DateTime(1), DateTime(9999, 12, 31));
      expect(range.monthCount, 9999 * 12);
      expect(range.monthIndex(range.last), range.monthCount - 1);
      expect(range.monthAt(range.monthCount - 1), DateTime(9999, 12));
    },
  );
}
