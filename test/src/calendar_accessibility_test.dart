import 'dart:ui' show Tristate;

import 'package:calendar_timeline/calendar_timeline.dart';
import 'package:calendar_timeline/src/timeline_row.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

import '../helper/helper.dart';

CalendarTimeline timeline({
  OnDateSelected? onSelected,
  SelectableDayPredicate? predicate,
  bool shrink = false,
  List<DateTime> markers = const [],
  String? locale,
}) => CalendarTimeline(
  initialDate: DateTime(2024, 1, 15),
  firstDate: DateTime(2024),
  lastDate: DateTime(2025, 12, 31),
  onDateSelected: onSelected ?? (_) {},
  selectableDayPredicate: predicate,
  isContainDots: markers,
  showYears: true,
  shrink: shrink,
  locale: locale,
  backIcon: const Icon(Icons.chevron_left),
  forwardIcon: const Icon(Icons.chevron_right),
);

void main() {
  testWidgets('day supports keyboard activation', (tester) async {
    DateTime? selected;
    await tester.pumpApp(timeline(onSelected: (date) => selected = date));
    final number = find.text('16');
    Focus.of(tester.element(number)).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(selected, DateTime(2024, 1, 16));
  });

  testWidgets('disabled days have no action and selected day has full label', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();

    var calls = 0;
    await tester.pumpApp(
      timeline(onSelected: (_) => calls++, predicate: (date) => date.day != 16),
    );
    await tester.tap(find.text('16'));
    await tester.pumpAndSettle();
    expect(calls, 0);
    final disabled = tester.getSemantics(
      find.bySemanticsLabel('Tuesday, January 16, 2024'),
    );
    expect(disabled.flagsCollection.isEnabled == Tristate.isTrue, isFalse);
    expect(disabled.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
    final selected = tester.getSemantics(
      find.bySemanticsLabel('Monday, January 15, 2024'),
    );
    expect(selected.flagsCollection.isSelected == Tristate.isTrue, isTrue);
    expect(selected.flagsCollection.isButton, isTrue);
    handle.dispose();
  });

  for (final width in [80.0, 240.0, 320.0, 1200.0]) {
    for (final shrink in [false, true]) {
      testWidgets('RTL at width $width, 200% text, compact=$shrink', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            supportedLocales: const [Locale('ar')],
            locale: const Locale('ar'),
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(2)),
              child: child!,
            ),
            home: Scaffold(
              body: Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: width,
                  child: timeline(shrink: shrink),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        final day = find.byType(DayItem).first;
        expect(tester.getSize(day).width, greaterThanOrEqualTo(48));
        expect(tester.getSize(day).height, greaterThanOrEqualTo(48));
      });
    }
  }

  testWidgets('regional locales need no caller initialization', (tester) async {
    await tester.pumpApp(timeline(locale: 'es-ES'));
    await tester.pumpAndSettle();
    expect(find.text('ENERO'), findsOneWidget);
    await tester.pumpApp(timeline(locale: 'not-a-locale'));
    await tester.pumpAndSettle();
    expect(find.text('JANUARY'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'arrow advances from selected day then follows manual scrolling',
    (tester) async {
      await tester.pumpApp(timeline());
      await tester.pumpAndSettle();
      final row = find.byType(TimelineRow).last;
      int leadingDay() {
        final viewport = tester.getRect(row).deflate(48);
        final days = find.descendant(of: row, matching: find.byType(DayItem));
        return days
            .evaluate()
            .where((element) {
              final rect = tester.getRect(find.byWidget(element.widget));
              return rect.right > viewport.left + 0.1 &&
                  rect.left < viewport.right;
            })
            .map((element) => (element.widget as DayItem).dayNumber)
            .reduce((a, b) => a < b ? a : b);
      }

      final next = find
          .descendant(of: row, matching: find.byType(IconButton))
          .last;
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(leadingDay(), 16);
      await tester.drag(
        find.descendant(
          of: row,
          matching: find.byType(ScrollablePositionedList),
        ),
        const Offset(-200, 0),
      );
      await tester.pumpAndSettle();
      final before = leadingDay();
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(leadingDay(), before + 1);
    },
  );

  testWidgets('many events stay bounded and expose their complete count', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();

    final markers = List.filled(10000, DateTime(2024, 1, 15, 18));
    await tester.pumpApp(timeline(markers: markers, shrink: true));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    final item = tester
        .widgetList<DayItem>(find.byType(DayItem))
        .singleWhere((item) => item.isSelected);
    expect(item.eventCount, 10000);
    expect(
      tester
          .getSemantics(find.bySemanticsLabel('Monday, January 15, 2024'))
          .getSemanticsData()
          .value,
      '10,000',
    );
    expect(find.byType(Container).evaluate().length, lessThan(100));
    semantics.dispose();
  });

  testWidgets('long date ranges build only visible items', (tester) async {
    await tester.pumpApp(
      CalendarTimeline(
        firstDate: DateTime(1),
        lastDate: DateTime(9999, 12, 31),
        initialDate: DateTime(5000, 6, 15),
        onDateSelected: (_) {},
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byType(MonthItem).evaluate().length, lessThan(30));
  });
}
