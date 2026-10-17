import 'package:calendar_timeline/calendar_timeline.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../helper/helper.dart';
import '../test_utils/test_utils.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('es');
  });

  group('CalendarTimeline', () {
    group('Render', () {
      testWidgets('a list of days', (tester) async {
        await tester.pumpApp(
          CalendarTimeline(
            firstDate: ParamFactory.firstDate,
            lastDate: ParamFactory.lastDate,
            initialDate: ParamFactory.initialDate,
            onDateSelected: (dateTime) {},
          ),
        );

        final dateDaysDifference =
            ParamFactory.lastDate.difference(ParamFactory.firstDate).inDays - 1;
        final foundDays = find.textContaining(RegExp('[0-9]'));
        expect(foundDays, findsNWidgets(dateDaysDifference));
      });
      testWidgets('a list of months in uppercase', (tester) async {
        await tester.pumpApp(
          CalendarTimeline(
            firstDate: ParamFactory.firstDate,
            lastDate: ParamFactory.lastDate,
            initialDate: ParamFactory.initialDate,
            onDateSelected: (dateTime) {},
          ),
        );

        final foundMonths = find.text(ParamFactory.monthName.toUpperCase());
        expect(foundMonths, findsNWidgets(1));
      });
      testWidgets('years if [showYears] is true', (tester) async {
        await tester.pumpApp(
          CalendarTimeline(
            firstDate: ParamFactory.firstDate,
            lastDate: ParamFactory.lastDate,
            initialDate: ParamFactory.initialDate,
            onDateSelected: (dateTime) {},
          ),
        );

        final foundYears = find.text(ParamFactory.yearName);
        expect(foundYears, findsNothing);
      });
      testWidgets('years are not displayed if [showYears] is false', (
        tester,
      ) async {
        await tester.pumpApp(
          CalendarTimeline(
            firstDate: ParamFactory.firstDate,
            lastDate: ParamFactory.lastDate,
            initialDate: ParamFactory.initialDate,
            showYears: ParamFactory.isShowed,
            onDateSelected: (dateTime) {},
          ),
        );

        final foundYears = find.text(ParamFactory.yearName);
        expect(foundYears, findsOneWidget);
      });
    });
    group('Style', () {
      testWidgets('show only a selected day', (tester) async {
        await tester.pumpApp(
          CalendarTimeline(
            firstDate: ParamFactory.firstDate,
            lastDate: ParamFactory.lastDate,
            initialDate: ParamFactory.initialDate,
            activeBackgroundDayColor: ParamFactory.activeColor,
            onDateSelected: (dateTime) {},
          ),
        );

        final foundActiveDays = find.byWidgetPredicate(
          (widget) => ParamFactory.isContainerWithColor(
            widget,
            ParamFactory.activeColor,
          ),
        );

        expect(foundActiveDays, findsOneWidget);
      });
      testWidgets('show only a selected month', (tester) async {
        await tester.pumpApp(
          CalendarTimeline(
            firstDate: ParamFactory.firstDate,
            lastDate: ParamFactory.lastDate,
            initialDate: ParamFactory.initialDate,
            onDateSelected: (dateTime) {},
          ),
        );

        final foundActiveDays = find.byWidgetPredicate(
          (widget) =>
              ParamFactory.isTextWithFontWeight(widget, ParamFactory.bold) &&
              (widget as Text).data == ParamFactory.monthName.toUpperCase(),
        );

        expect(foundActiveDays, findsOneWidget);
      });
    });
    group('Method', () {
      testWidgets('when tap a day or month call [onDateSelected]', (
        tester,
      ) async {
        var methodCalls = 0;
        int onTap() => methodCalls++;

        await tester.pumpApp(
          CalendarTimeline(
            firstDate: ParamFactory.firstDate,
            lastDate: ParamFactory.lastDate,
            initialDate: ParamFactory.initialDate,
            onDateSelected: (dateTime) => onTap(),
          ),
        );

        expect(methodCalls, isZero);

        final dayWidget = find.text('3');
        await tester.tap(dayWidget);
        expect(methodCalls, 1);
      });
    });
  });
}
