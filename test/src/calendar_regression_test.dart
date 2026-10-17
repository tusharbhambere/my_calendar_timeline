import 'package:calendar_timeline/calendar_timeline.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helper/helper.dart';

CalendarTimeline calendar({
  DateTime? first,
  DateTime? last,
  DateTime? initial,
  bool showYears = false,
  OnDateSelected? onSelected,
  SelectableDayPredicate? predicate,
}) => CalendarTimeline(
  firstDate: first ?? DateTime(2024),
  lastDate: last ?? DateTime(2025, 12, 31),
  initialDate: initial ?? DateTime(2024, 1, 15),
  showYears: showYears,
  onDateSelected: onSelected ?? (_) {},
  selectableDayPredicate: predicate,
);

void main() {
  testWidgets('single-day range includes its month and year', (tester) async {
    final date = DateTime(2024, 2, 29);
    await tester.pumpApp(
      calendar(first: date, last: date, initial: date, showYears: true),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('29'), findsOneWidget);
    expect(find.text('FEBRUARY'), findsOneWidget);
    expect(find.text('2024'), findsOneWidget);
  });

  testWidgets('inclusive end on January 1 is visible', (tester) async {
    await tester.pumpApp(
      calendar(last: DateTime(2025), initial: DateTime(2025), showYears: true),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2025'), findsOneWidget);
  });

  testWidgets('date bounds ignore the time of day', (tester) async {
    await tester.pumpApp(
      calendar(
        first: DateTime(2024, 1, 1, 18),
        last: DateTime(2024, 1, 3),
        initial: DateTime(2024, 1, 3, 23),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('only the tapped day stays selected', (tester) async {
    await tester.pumpApp(calendar());
    await tester.tap(find.text('16'));
    await tester.pumpAndSettle();
    final selected = tester
        .widgetList<DayItem>(find.byType(DayItem))
        .where((day) => day.isSelected)
        .toList();
    expect(selected.map((day) => day.dayNumber), [16]);
  });

  testWidgets('parent rebuild preserves browsed month', (tester) async {
    await tester.pumpApp(calendar());
    await tester.tap(find.text('FEBRUARY'));
    await tester.pumpAndSettle();
    await tester.pumpApp(calendar());
    await tester.pumpAndSettle();
    final selectedMonth = tester
        .widgetList<MonthItem>(find.byType(MonthItem))
        .singleWhere((month) => month.isSelected);
    expect(selectedMonth.name.toUpperCase(), 'FEBRUARY');
    expect(
      tester
          .widgetList<DayItem>(find.byType(DayItem))
          .where((day) => day.isSelected),
      isEmpty,
    );
  });

  testWidgets('range update refreshes days without changing initialDate', (
    tester,
  ) async {
    await tester.pumpApp(calendar(last: DateTime(2024, 1, 31)));
    await tester.pumpApp(calendar(last: DateTime(2024, 1, 16)));
    await tester.pumpAndSettle();
    expect(
      tester
          .widgetList<DayItem>(find.byType(DayItem))
          .every((day) => day.dayNumber <= 16),
      isTrue,
    );
  });

  testWidgets('uncontrolled selection survives parent and theme rebuilds', (
    tester,
  ) async {
    Widget app(Brightness brightness) => MaterialApp(
      theme: ThemeData(brightness: brightness),
      home: Scaffold(body: calendar()),
    );
    await tester.pumpWidget(app(Brightness.light));
    await tester.tap(find.text('16'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(app(Brightness.dark));
    await tester.pumpAndSettle();
    final selected = tester
        .widgetList<DayItem>(find.byType(DayItem))
        .singleWhere((day) => day.isSelected);
    expect(selected.dayNumber, 16);
  });

  testWidgets('browsing a year never invents a selected day or callback', (
    tester,
  ) async {
    var callbacks = 0;
    await tester.pumpApp(
      calendar(showYears: true, onSelected: (_) => callbacks++),
    );
    await tester.tap(find.text('2025'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widgetList<DayItem>(find.byType(DayItem))
          .where((day) => day.isSelected),
      isEmpty,
    );
    await tester.drag(find.byType(YearItem).first, const Offset(300, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('2024'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widgetList<DayItem>(find.byType(DayItem))
          .singleWhere((day) => day.isSelected)
          .dayNumber,
      15,
    );
    expect(callbacks, 0);
  });

  testWidgets('changed initial date reveals the new month and day', (
    tester,
  ) async {
    await tester.pumpApp(calendar());
    await tester.pumpApp(
      calendar(initial: DateTime(2025, 2, 28), showYears: true),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('FEBRUARY'), findsOneWidget);
    expect(
      tester
          .widgetList<DayItem>(find.byType(DayItem))
          .singleWhere((day) => day.isSelected)
          .dayNumber,
      28,
    );
  });

  testWidgets('predicate update returns an invalid selection to initialDate', (
    tester,
  ) async {
    await tester.pumpApp(calendar());
    await tester.tap(find.text('16'));
    await tester.pumpAndSettle();
    await tester.pumpApp(calendar(predicate: (date) => date.day != 16));
    await tester.pumpAndSettle();
    expect(
      tester
          .widgetList<DayItem>(find.byType(DayItem))
          .singleWhere((day) => day.isSelected)
          .dayNumber,
      15,
    );
  });

  test('invalid inputs fail consistently with ArgumentError', () {
    expect(() => calendar(first: DateTime(2026)), throwsArgumentError);
    expect(() => calendar(initial: DateTime(2023)), throwsArgumentError);
    expect(() => calendar(predicate: (_) => false), throwsArgumentError);
    expect(
      () => CalendarTimeline(
        initialDate: DateTime(2024),
        firstDate: DateTime(2024),
        lastDate: DateTime(2024),
        width: 0,
        onDateSelected: (_) {},
      ),
      throwsArgumentError,
    );
  });

  testWidgets('event dot stays centered under the last day', (tester) async {
    await tester.pumpApp(
      CalendarTimeline(
        initialDate: DateTime(2024, 1, 31),
        firstDate: DateTime(2024),
        lastDate: DateTime(2024, 1, 31),
        isContainDots: [DateTime(2024, 1, 31)],
        onDateSelected: (_) {},
      ),
    );
    await tester.pumpAndSettle();
    final day = find.byWidgetPredicate(
      (widget) => widget is DayItem && widget.dayNumber == 31,
    );
    final dots = find.descendant(
      of: day,
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Container &&
            widget.decoration is BoxDecoration &&
            (widget.decoration! as BoxDecoration).shape == BoxShape.circle,
      ),
    );
    expect(tester.getSize(day).width, lessThan(200));
    expect(
      tester.getCenter(dots.last).dx,
      closeTo(tester.getCenter(day).dx, 0.1),
    );
  });

  testWidgets('scrolling to the end keeps the final date visible', (
    tester,
  ) async {
    await tester.pumpApp(calendar(last: DateTime(2024, 1, 31)));
    await tester.drag(find.text('15'), const Offset(-5000, 0));
    await tester.pumpAndSettle();
    final lastDay = find.byWidgetPredicate(
      (widget) => widget is DayItem && widget.dayNumber == 31,
    );
    expect(
      tester
          .getRect(lastDay)
          .overlaps(tester.getRect(find.byType(CalendarTimeline))),
      isTrue,
    );
  });
}
