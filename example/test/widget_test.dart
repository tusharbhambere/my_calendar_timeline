import 'package:calendar_timeline/calendar_timeline.dart';
import 'package:example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('example selects dates, toggles rows, and resets to today', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    final initial = tester
        .widget<CalendarTimeline>(find.byType(CalendarTimeline))
        .initialDate;
    final cells = tester.widgetList<DayItem>(find.byType(DayItem));
    final other = cells.firstWhere(
      (day) => !day.isSelected && day.dayNumber != initial.day,
    );
    await tester.tap(find.byWidget(other));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<CalendarTimeline>(find.byType(CalendarTimeline))
          .initialDate
          .day,
      other.dayNumber,
    );
    await tester.tap(find.text('Back to today'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<CalendarTimeline>(find.byType(CalendarTimeline))
          .initialDate,
      initial,
    );
    await tester.tap(find.text('Show years'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<CalendarTimeline>(find.byType(CalendarTimeline)).showYears,
      isFalse,
    );
    await tester.tap(find.text('Compact calendar'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<CalendarTimeline>(find.byType(CalendarTimeline)).shrink,
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('example scrolls on small screens at large text sizes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: const HomePage(),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text('Compact calendar'),
      100,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Compact calendar'), findsOneWidget);
  });
}
