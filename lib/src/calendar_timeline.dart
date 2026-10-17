import 'dart:async';
import 'dart:math' as math;

import 'package:calendar_timeline/src/calendar_range.dart';
import 'package:calendar_timeline/src/day_item.dart';
import 'package:calendar_timeline/src/month_item.dart';
import 'package:calendar_timeline/src/timeline_row.dart';
import 'package:calendar_timeline/src/year_item.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

typedef OnDateSelected = void Function(DateTime);

/// A horizontal date picker with inclusive, calendar-only date bounds.
///
/// Changing [initialDate] selects and reveals that date. Other parent rebuilds
/// preserve the user's selection and the month they are browsing. Browsing a
/// month or year does not select a date or invoke [onDateSelected].
class CalendarTimeline extends StatefulWidget {
  new({
    required DateTime initialDate,
    required DateTime firstDate,
    required DateTime lastDate,
    required this.onDateSelected,
    this.selectableDayPredicate,
    this.leftMargin = 0,
    this.dayColor,
    this.activeDayColor,
    this.activeBackgroundDayColor,
    this.monthColor,
    this.dotsColor,
    this.dayNameColor,
    this.height = 80,
    this.width = 60,
    this.shrinkHeight = 50,
    this.shrinkWidth = 33,
    this.fontSize = 32,
    this.shrinkFontSize = 14,
    this.dayNameFontSize = 14,
    this.shrinkDayNameFontSize = 9,
    this.shrink = false,
    this.locale,
    this.showYears = false,
    this.backIcon,
    this.forwardIcon,
    this.monthHeight,
    this.isContainDots = const [],
    super.key,
  }) : initialDate = CalendarRange.dateOnly(initialDate),
       firstDate = CalendarRange.dateOnly(firstDate),
       lastDate = CalendarRange.dateOnly(lastDate) {
    if (this.firstDate.isAfter(this.lastDate) ||
        this.initialDate.isBefore(this.firstDate) ||
        this.initialDate.isAfter(this.lastDate)) {
      throw ArgumentError('Expected firstDate <= initialDate <= lastDate.');
    }
    if (selectableDayPredicate != null &&
        !selectableDayPredicate!(this.initialDate)) {
      throw ArgumentError('initialDate must satisfy selectableDayPredicate.');
    }
    final dimensions = [
      height,
      width,
      shrinkHeight,
      shrinkWidth,
      fontSize,
      shrinkFontSize,
      dayNameFontSize,
      shrinkDayNameFontSize,
      ?monthHeight,
    ];
    if (dimensions.any((value) => !value.isFinite || value <= 0) ||
        !leftMargin.isFinite ||
        leftMargin < 0) {
      throw ArgumentError('Sizes must be finite and positive; margin >= 0.');
    }
  }
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final SelectableDayPredicate? selectableDayPredicate;
  final OnDateSelected onDateSelected;
  final double leftMargin;
  final Color? dayColor;
  final Color? activeDayColor;
  final Color? activeBackgroundDayColor;
  final Color? monthColor;
  final Color? dotsColor;
  final Color? dayNameColor;
  final double height;
  final double? monthHeight;
  final double width;
  final double shrinkHeight;
  final double shrinkWidth;
  final double fontSize;
  final double shrinkFontSize;
  final double dayNameFontSize;
  final double shrinkDayNameFontSize;
  final bool shrink;
  final String? locale;
  final Widget? backIcon;
  final Widget? forwardIcon;
  final List<DateTime> isContainDots;

  /// If true, it will show a separate row for the years.
  /// It defaults to false
  final bool showYears;

  @override
  State<CalendarTimeline> createState() => _CalendarTimelineState();
}

class _CalendarTimelineState extends State<CalendarTimeline> {
  late CalendarRange _range;
  late CalendarRange _months;
  late DateTime _selected;
  late DateTime _displayed;
  late List<DateTime> _days;
  late DateFormat _monthFormat;
  late DateFormat _yearFormat;
  late DateFormat _monthYearFormat;
  late DateFormat _weekdayFormat;
  late DateFormat _fullDateFormat;
  Map<DateTime, int> _markers = {};
  String? _locale;
  var _revision = 0;

  @override
  void initState() {
    super.initState();
    // intl installs the bundled symbols synchronously before returning its
    // completed Future; no network or per-cell initialization is needed.
    unawaited(initializeDateFormatting());
    _selected = widget.initialDate;
    _displayed = _selected;
    _updateRange();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _updateFormats();
  }

  @override
  void didUpdateWidget(CalendarTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialDate != oldWidget.initialDate) {
      _selected = widget.initialDate;
      _displayed = _selected;
      _revision++;
    }
    if (widget.firstDate != oldWidget.firstDate ||
        widget.lastDate != oldWidget.lastDate ||
        widget.showYears != oldWidget.showYears) {
      _revision++;
    }
    _updateRange();
    _updateFormats();
  }

  void _updateFormats() {
    final requested =
        (widget.locale ?? Localizations.localeOf(context).toString())
            .replaceAll('-', '_');
    final locale = Intl.verifiedLocale(
      requested,
      DateFormat.localeExists,
      onFailure: (_) => 'en',
    );
    if (_locale == locale) return;
    _locale = locale;
    _monthFormat = DateFormat.MMMM(locale);
    _yearFormat = DateFormat.y(locale);
    _monthYearFormat = DateFormat.yMMMM(locale);
    _weekdayFormat = DateFormat.E(locale);
    _fullDateFormat = DateFormat.yMMMMEEEEd(locale);
  }

  void _updateRange() {
    _range = CalendarRange(widget.firstDate, widget.lastDate);
    if (_selected != _range.clamp(_selected) ||
        widget.selectableDayPredicate?.call(_selected) == false) {
      _selected = widget.initialDate;
    }
    _displayed = _range.clamp(_displayed);
    _months = widget.showYears ? _range.forYear(_displayed.year) : _range;
    _days = _range.daysIn(_displayed);
    _markers = {};
    for (final date in widget.isContainDots) {
      final day = CalendarRange.dateOnly(date);
      _markers.update(day, (count) => count + 1, ifAbsent: () => 1);
    }
  }

  void _browse(DateTime date) {
    setState(() {
      _displayed = _range.clamp(date);
      _months = widget.showYears ? _range.forYear(_displayed.year) : _range;
      _days = _range.daysIn(_displayed);
    });
  }

  void _select(DateTime date) {
    if (widget.selectableDayPredicate?.call(date) == false) return;
    setState(() => _selected = date);
    widget.onDateSelected(date);
  }

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final double rowHeight = math.max(48, scaler.scale(20) * 1.2 + 24);
    final cellHeight = DayItem.minimumHeight(
      context,
      height: widget.shrink ? widget.shrinkHeight : widget.height,
      fontSize: widget.shrink ? widget.shrinkFontSize : widget.fontSize,
      dayNameFontSize: widget.shrink
          ? widget.shrinkDayNameFontSize
          : widget.dayNameFontSize,
    );
    final localizations = MaterialLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showYears)
          TimelineRow(
            key: ValueKey('years-$_revision'),
            itemCount: _range.yearCount,
            initialIndex: _displayed.year - _range.first.year,
            height: rowHeight,
            margin: widget.leftMargin,
            backIcon: widget.backIcon,
            forwardIcon: widget.forwardIcon,
            previousTooltip: localizations.previousPageTooltip,
            nextTooltip: localizations.nextPageTooltip,
            itemBuilder: (context, index) => Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: YearItem(
                name: _yearFormat.format(_range.yearAt(index)),
                isSelected: _range.first.year + index == _displayed.year,
                small: false,
                shrink: widget.shrink,
                color: widget.monthColor,
                onTap: () => _browse(_range.yearAt(index)),
              ),
            ),
          ),
        TimelineRow(
          key: ValueKey('months-$_revision-${_months.first.year}'),
          itemCount: _months.monthCount,
          initialIndex: _months.monthIndex(_displayed),
          height: math.max(widget.monthHeight ?? 48, rowHeight),
          margin: widget.leftMargin,
          backIcon: widget.backIcon,
          forwardIcon: widget.forwardIcon,
          previousTooltip: localizations.previousMonthTooltip,
          nextTooltip: localizations.nextMonthTooltip,
          itemBuilder: (context, index) {
            final month = _months.monthAt(index);
            return Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: Row(
                children: [
                  if (!widget.showYears && month.month == 1 && index > 0)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 10),
                      child: YearItem(
                        name: _yearFormat.format(month),
                        color: widget.monthColor,
                        shrink: widget.shrink,
                        onTap: () {},
                      ),
                    ),
                  MonthItem(
                    name: _monthFormat.format(month),
                    semanticLabel: _monthYearFormat.format(month),
                    isSelected: index == _months.monthIndex(_displayed),
                    color: widget.monthColor,
                    activeColor: widget.activeBackgroundDayColor,
                    shrink: widget.shrink,
                    onTap: () => _browse(month),
                  ),
                ],
              ),
            );
          },
        ),
        TimelineRow(
          key: ValueKey(
            'days-$_revision-${_displayed.year}-${_displayed.month}',
          ),
          itemCount: _days.length,
          initialIndex: _days.contains(_selected)
              ? _days.indexOf(_selected)
              : 0,
          height: cellHeight + 20,
          margin: widget.leftMargin,
          backIcon: widget.backIcon,
          forwardIcon: widget.forwardIcon,
          previousTooltip: localizations.previousPageTooltip,
          nextTooltip: localizations.nextPageTooltip,
          itemBuilder: (context, index) {
            final day = _days[index];
            return DayItem(
              dayNumber: day.day,
              shortName: _weekdayFormat.format(day),
              semanticLabel: _fullDateFormat.format(day),
              eventCount: _markers[day] ?? 0,
              isSelected: day == _selected,
              available: widget.selectableDayPredicate?.call(day) ?? true,
              onTap: () => _select(day),
              dayColor: widget.dayColor,
              activeDayColor: widget.activeDayColor,
              activeDayBackgroundColor: widget.activeBackgroundDayColor,
              dotsColor: widget.dotsColor,
              dayNameColor: widget.dayNameColor,
              height: widget.height,
              width: widget.width,
              shrinkHeight: widget.shrinkHeight,
              shrinkWidth: widget.shrinkWidth,
              fontSize: widget.fontSize,
              shrinkFontSize: widget.shrinkFontSize,
              dayNameFontSize: widget.dayNameFontSize,
              shrinkDayNameFontSize: widget.shrinkDayNameFontSize,
              shrink: widget.shrink,
            );
          },
        ),
      ],
    );
  }
}
