/// Calendar-only arithmetic, independent of time zones and daylight saving.
class CalendarRange {
  new(DateTime first, DateTime last)
    : first = dateOnly(first),
      last = dateOnly(last);

  final DateTime first;
  final DateTime last;

  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static int monthNumber(DateTime date) => date.year * 12 + date.month - 1;

  int get yearCount => last.year - first.year + 1;
  int get monthCount => monthNumber(last) - monthNumber(first) + 1;

  DateTime clamp(DateTime date) {
    final normalized = dateOnly(date);
    if (normalized.isBefore(first)) return first;
    if (normalized.isAfter(last)) return last;
    return normalized;
  }

  DateTime yearAt(int index) => DateTime(first.year + index);

  DateTime monthAt(int index) => DateTime(first.year, first.month + index);

  int monthIndex(DateTime date) => monthNumber(date) - monthNumber(first);

  List<DateTime> daysIn(DateTime month) {
    final start = month.year == first.year && month.month == first.month
        ? first.day
        : 1;
    final end = month.year == last.year && month.month == last.month
        ? last.day
        : DateTime(month.year, month.month + 1, 0).day;
    return [
      for (var day = start; day <= end; day++)
        DateTime(month.year, month.month, day),
    ];
  }

  CalendarRange forYear(int year) =>
      CalendarRange(clamp(DateTime(year)), clamp(DateTime(year, 12, 31)));
}
