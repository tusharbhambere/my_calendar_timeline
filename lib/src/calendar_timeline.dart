import 'package:calendar_timeline/src/day_item.dart';
import 'package:calendar_timeline/src/month_item.dart';
import 'package:calendar_timeline/src/util/utils.dart';
import 'package:calendar_timeline/src/year_item.dart';
import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:scrollable_positioned_list/scrollable_positioned_list.dart';

typedef OnDateSelected = void Function(DateTime);

/// Creates a minimal, small profile calendar to select specific dates.
/// [initialDate] must not be [null], the same or after [firstDate] and
/// the same or before [lastDate]. [firstDate] must not be [null].
/// [lastDate] must not be null and the same or after [firstDate]
class CalendarTimeline extends StatefulWidget {
  CalendarTimeline({
    Key? key,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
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
  })  : assert(
          initialDate.difference(firstDate).inDays >= 0,
          'initialDate must be on or after firstDate',
        ),
        assert(
          !initialDate.isAfter(lastDate),
          'initialDate must be on or before lastDate',
        ),
        assert(
          !firstDate.isAfter(lastDate),
          'lastDate must be on or after firstDate',
        ),
        assert(
          selectableDayPredicate == null || selectableDayPredicate(initialDate),
          'Provided initialDate must satisfy provided selectableDayPredicate',
        ),
        assert(
          locale == null || dateTimeSymbolMap().containsKey(locale),
          "Provided locale value doesn't exist",
        ),
        super(key: key);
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
  final ItemScrollController _controllerYear = ItemScrollController();
  final ItemScrollController _controllerMonth = ItemScrollController();
  final ItemScrollController _controllerDay = ItemScrollController();

  int? _yearSelectedIndex;
  int? _monthSelectedIndex;
  int? _daySelectedIndex;
  late double _scrollAlignment;

  final List<DateTime> _years = [];
  final List<DateTime> _months = [];
  final List<DateTime> _days = [];
  late DateTime _selectedDate;

  late String _locale;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _initCalendar();
  }

  @override
  void didUpdateWidget(CalendarTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialDate != _selectedDate ||
        widget.showYears != oldWidget.showYears) {
      _initCalendar();
    }
  }

  /// Initializes the calendar. It will be executed every time a new date is selected
  void _initCalendar() {
    _locale = widget.locale ?? Localizations.localeOf(context).languageCode;
    initializeDateFormatting(_locale);
    _selectedDate = widget.initialDate;
    if (widget.showYears) {
      _generateYears();
      _selectedYearIndex();
      _moveToYearIndex(_yearSelectedIndex ?? 0);
    }
    _generateMonths(_selectedDate);
    _selectedMonthIndex();
    _moveToMonthIndex(_monthSelectedIndex ?? 0);
    _generateDays(_selectedDate);
    _selectedDayIndex();
    _moveToDayIndex(_daySelectedIndex ?? 0);
  }

  /// It will populate the [_years] list with the years between firstDate and lastDate
  void _generateYears() {
    _years.clear();
    var date = widget.firstDate;
    while (date.isBefore(widget.lastDate)) {
      _years.add(date);
      date = DateTime(date.year + 1);
    }
    // firstDate == lastDate (or an inverted range) used to leave this empty,
    // which made `_selectedYearIndex` -1 and the scroll buttons' clamp throw.
    if (_years.isEmpty) _years.add(DateTime(widget.firstDate.year));
  }

  /// It will populate the [_months] list. If [widget.showYears] is true, it will add from January
  /// to December, unless the selected year is the [widget.firstDate.year] or the [widget.lastDate.year].
  /// In that case it will only from and up to the allowed months in [widget.firstDate] and [widget.lastDate].
  /// By default, when [widget.showYears] is false, it will add all months from [widget.firstDate] to
  /// [widget.lastDate] and all in between
  void _generateMonths(DateTime? selectedDate) {
    _months.clear();
    if (widget.showYears) {
      final month = selectedDate!.year == widget.firstDate.year
          ? widget.firstDate.month
          : 1;
      var date = DateTime(selectedDate.year, month);
      while (date.isBefore(DateTime(selectedDate.year + 1)) &&
          date.isBefore(widget.lastDate)) {
        _months.add(date);
        date = DateTime(date.year, date.month + 1);
      }
    } else {
      var date = DateTime(widget.firstDate.year, widget.firstDate.month);
      while (date.isBefore(widget.lastDate)) {
        _months.add(date);
        date = DateTime(date.year, date.month + 1);
      }
    }
  }

  /// It will populate the [_days] list with all the allowed days. Adding all days of the month
  /// when the [selectedDate.month] is not the first or the last in [widget.firstDate] or [widget.lastDate].
  /// In that case it will only show the allowed days from and up to the specified in [widget.firstDate]
  /// and [widget.lastDate]
  void _generateDays(DateTime? selectedDate) {
    _days.clear();
    for (var i = 1; i <= 31; i++) {
      final day = DateTime(selectedDate!.year, selectedDate.month, i);
      if (day.difference(widget.firstDate).inDays < 0) continue;
      if (day.month != selectedDate.month || day.isAfter(widget.lastDate)) {
        break;
      }
      _days.add(day);
    }
  }

  void _selectedYearIndex() {
    final index = _years.indexWhere(
      (yearDate) => yearDate.year == _selectedDate.year,
    );
    // Never keep a negative index: ScrollablePositionedList builds
    // `initialScrollIndex` directly and `_years[-1]` throws a RangeError.
    _yearSelectedIndex = index < 0 ? 0 : index;
  }

  void _selectedMonthIndex() {
    if (widget.showYears) {
      _monthSelectedIndex = _months.indexOf(
        _months
            .firstWhere((monthDate) => monthDate.month == _selectedDate.month),
      );
    } else {
      _monthSelectedIndex = _months.indexOf(
        _months.firstWhere(
          (monthDate) =>
              monthDate.year == _selectedDate.year &&
              monthDate.month == _selectedDate.month,
        ),
      );
    }
  }

  void _selectedDayIndex() {
    _daySelectedIndex = _days.indexOf(
      _days.firstWhere((dayDate) => dayDate.day == _selectedDate.day),
    );
  }

  /// Scroll to index year
  void _moveToYearIndex(int index) {
    if (_controllerYear.isAttached) {
      _controllerYear.scrollTo(
        index: index,
        alignment: _scrollAlignment,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeIn,
      );
    }
  }

  /// Scroll to index month
  void _moveToMonthIndex(int index) {
    if (_controllerMonth.isAttached) {
      _controllerMonth.scrollTo(
        index: index,
        alignment: _scrollAlignment,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeIn,
      );
    }
  }

  /// Scroll to index day
  void _moveToDayIndex(int index) {
    if (_controllerDay.isAttached) {
      _controllerDay.scrollTo(
        index: index,
        alignment: _scrollAlignment,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeIn,
      );
    }
  }

  void _onSelectYear(int index) {
    // Move to selected year
    _yearSelectedIndex = index;
    _moveToYearIndex(index);

    // Reset month and day index
    _monthSelectedIndex = 0;
    _daySelectedIndex = 0;

    // Regenerate months and days
    final date = _years[index];
    if (widget.showYears) {
      _generateMonths(date);
      _moveToMonthIndex(0);
    }
    _generateDays(date);
    _moveToDayIndex(0);
    setState(() {});
  }

  void _onSelectMonth(int index) {
    // Move to selected month
    _monthSelectedIndex = index;
    _moveToMonthIndex(index);

    // Reset day index
    _daySelectedIndex = null;

    // Regenerate days
    _generateDays(_months[index]);
    _moveToDayIndex(0);
    setState(() {});
  }

  void _onSelectDay(int index) {
    // Move to selected day
    _daySelectedIndex = index;
    _moveToDayIndex(index);
    setState(() {});

    // Notify to callback
    _selectedDate = _days[index];
    widget.onDateSelected(_selectedDate);
  }

  bool _isSelectedDay(int index) =>
      _monthSelectedIndex != null &&
      (index == _daySelectedIndex || index == _indexOfDay(_selectedDate));

  int _indexOfDay(DateTime date) {
    try {
      return _days.indexOf(
        _days.firstWhere(
          (dayDate) =>
              dayDate.day == date.day &&
              dayDate.month == date.month &&
              dayDate.year == date.year,
        ),
      );
    } catch (_) {
      return -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    _scrollAlignment = widget.leftMargin / MediaQuery.of(context).size.width;
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (widget.showYears) _buildYearList(),
        _buildMonthList(),
        _buildDayList(),
      ],
    );
  }

  /// Creates the row with all the years in the calendar. It will only show if
  /// [widget.showYears] is set to true. It is false by default
  int _currentYearIndex = 0;
  Widget _buildYearList() {
    return SizedBox(
      key: const Key('ScrollableYearList'),
      height: 40,
      child: Row(
        children: [
          // Left Scroll Button (1 year back)
          if (widget.backIcon != null)
            IconButton(
              icon: widget.backIcon!,
              onPressed: () {
                // Scroll 1 year back, but not below index 0
                final targetIndex =
                    (_currentYearIndex - 1).clamp(0, _years.isEmpty ? 0 : _years.length - 1);

                // Scroll to the target index
                _controllerYear.scrollTo(
                  index: targetIndex,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );

                // Update the current index
                setState(() {
                  _currentYearIndex = targetIndex;
                });
              },
            ),
          Expanded(
            child: ScrollablePositionedList.builder(
              initialScrollIndex: (_yearSelectedIndex ?? 0).clamp(
                0,
                _years.isEmpty ? 0 : _years.length - 1,
              ),
              initialAlignment: _scrollAlignment,
              itemScrollController: _controllerYear,
              padding: EdgeInsets.only(left: widget.leftMargin),
              scrollDirection: Axis.horizontal,
              itemCount: _years.length,
              itemBuilder: (BuildContext context, int index) {
                if (index < 0 || index >= _years.length) {
                  return const SizedBox.shrink();
                }
                final currentDate = _years[index];
                final yearName = DateFormat.y(_locale).format(currentDate);

                return Padding(
                  padding: const EdgeInsets.only(right: 12, left: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      YearItem(
                        isSelected: _yearSelectedIndex == index,
                        name: yearName,
                        onTap: () => _onSelectYear(index),
                        color: widget.monthColor,
                        small: false,
                        shrink: widget.shrink,
                      ),
                      if (index == _years.length - 1)
                        // Last element to take space to do scroll to left side
                        SizedBox(
                          width: MediaQuery.of(context).size.width -
                              widget.leftMargin -
                              (yearName.length * 10),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
          // Right Scroll Button (1 year forward)
          if (widget.forwardIcon != null)
            IconButton(
              icon: widget.forwardIcon!,
              onPressed: () {
                // Scroll 1 year forward, but not beyond the last index
                final targetIndex =
                    (_currentYearIndex + 1).clamp(0, _years.isEmpty ? 0 : _years.length - 1);

                // Scroll to the target index
                _controllerYear.scrollTo(
                  index: targetIndex,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );

                // Update the current index
                setState(() {
                  _currentYearIndex = targetIndex;
                });
              },
            ),
        ],
      ),
    );
  }

  /// Creates the row with all the months in the calendar. If [widget.showYears] is set to true
  /// it will only show the months allowed in the selected year. By default it will show all
  /// months in the calendar and the small version of [YearItem] for each year in between
  int _currentMonthIndex = 15;
  Widget _buildMonthList() {
    return SizedBox(
      height: widget.monthHeight ?? 30,
      child: Row(
        children: [
          // Left Scroll Button (1 month back)
          if (widget.backIcon != null)
            IconButton(
              icon: widget.backIcon!,
              onPressed: () {
                // Scroll 1 month back, but not below index 0
                final targetIndex =
                    (_currentMonthIndex - 1).clamp(0, _months.length - 1);

                // Scroll to the target index
                _controllerMonth.scrollTo(
                  index: targetIndex,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );

                // Update the current index
                setState(() {
                  _currentMonthIndex = targetIndex;
                });
              },
            ),
          Expanded(
            child: ScrollablePositionedList.builder(
              initialScrollIndex: _monthSelectedIndex ?? 0,
              initialAlignment: _scrollAlignment,
              itemScrollController: _controllerMonth,
              padding: EdgeInsets.only(left: widget.leftMargin),
              scrollDirection: Axis.horizontal,
              itemCount: _months.length,
              itemBuilder: (BuildContext context, int index) {
                final currentDate = _months[index];
                final monthName = DateFormat.MMMM(_locale).format(currentDate);

                return Padding(
                  padding: const EdgeInsets.only(right: 12, left: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      if (widget.firstDate.year != currentDate.year &&
                          currentDate.month == 1 &&
                          !widget.showYears)
                        Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: YearItem(
                            name: DateFormat.y(_locale).format(currentDate),
                            color: widget.monthColor,
                            onTap: () {},
                            shrink: widget.shrink,
                          ),
                        ),
                      MonthItem(
                        isSelected: _monthSelectedIndex == index,
                        name: monthName,
                        onTap: () => _onSelectMonth(index),
                        color: widget.monthColor,
                        shrink: widget.shrink,
                        activeColor: widget.activeBackgroundDayColor,
                      ),
                      if (index == _months.length - 1)
                        // Last element to take space to do scroll to left side
                        SizedBox(
                          width: MediaQuery.of(context).size.width -
                              widget.leftMargin -
                              (monthName.length * 10),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
          // Right Scroll Button (1 month forward)
          if (widget.forwardIcon != null)
            IconButton(
              icon: widget.forwardIcon!,
              onPressed: () {
                // Scroll 1 month forward, but not beyond the last index
                final targetIndex =
                    (_currentMonthIndex + 1).clamp(0, _months.length - 1);

                // Scroll to the target index
                _controllerMonth.scrollTo(
                  index: targetIndex,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );

                // Update the current index
                setState(() {
                  _currentMonthIndex = targetIndex;
                });
              },
            ),
        ],
      ),
    );
  }

  int _currentIndex = 10;

  /// Creates the row with the day of the [selectedDate.month]. If the
  /// [selectedDate.year] && [selectedDate.month] is the [widget.firstDate] or [widget.lastDate]
  /// the days show will be the available
  Widget _buildDayList() {
    return SizedBox(
      height: widget.shrink ? widget.shrinkHeight : widget.height + 20,
      child: Row(
        children: [
          // Left Scroll Button (2 days back)
          if (widget.backIcon != null)
            IconButton(
              icon: widget.backIcon!,
              onPressed: () {
                // Scroll 2 days back, but not below index 0
                final targetIndex =
                    (_currentIndex - 2).clamp(0, _days.length - 1);

                // Scroll to the target index
                _controllerDay.scrollTo(
                  index: targetIndex,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );

                // Update the current index
                setState(() {
                  _currentIndex = targetIndex;
                });
              },
            ),
          Expanded(
            child: ScrollablePositionedList.builder(
              itemScrollController: _controllerDay,
              initialScrollIndex: _daySelectedIndex ?? 0,
              initialAlignment: _scrollAlignment,
              scrollDirection: Axis.horizontal,
              itemCount: _days.length,
              padding: EdgeInsets.only(left: widget.leftMargin, right: 6),
              itemBuilder: (BuildContext context, int index) {
                final currentDay = _days[index];
                final shortName =
                    DateFormat.E(_locale).format(currentDay).capitalize();
                final isPresetDates = widget.isContainDots
                    .where(
                      (element) =>
                          element.day == currentDay.day &&
                          element.month == currentDay.month &&
                          element.year == currentDay.year,
                    )
                    .toList();
                // Keep the day cell (number + dots) tightly wrapped in its own
                // Column, and place the trailing scroll spacer as a sibling in
                // the outer Row. Otherwise, on the last day the spacer widens
                // the Column and the centered dots detach from the day number.
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        DayItem(
                          isSelected: _isSelectedDay(index),
                          dayNumber: currentDay.day,
                          shortName: shortName.length > 3
                              ? shortName.substring(0, 3)
                              : shortName,
                          onTap: () => _onSelectDay(index),
                          available: widget.selectableDayPredicate == null ||
                              widget.selectableDayPredicate!(currentDay),
                          dayColor: widget.dayColor,
                          activeDayColor: widget.activeDayColor,
                          activeDayBackgroundColor:
                              widget.activeBackgroundDayColor,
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
                        ),
                        if (isPresetDates.isNotEmpty) ...[
                          const SizedBox(
                            height: 5,
                          ),
                          Wrap(
                            spacing: 3,
                            runSpacing: 2,
                            children: isPresetDates
                                .map(
                                  (e) => Container(
                                    margin: const EdgeInsets.only(right: 2),
                                    width: 10,
                                    height: 10,
                                    decoration: const BoxDecoration(
                                      color: Colors.green,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                )
                                .toList(),
                          ),
                        ],
                      ],
                    ),
                    if (index == _days.length - 1)
                      // Last element to take space to do scroll to left side
                      SizedBox(
                        width: MediaQuery.of(context).size.width -
                            widget.leftMargin -
                            65,
                      ),
                  ],
                );
              },
            ),
          ),
          // Right Scroll Button (7 days forward)
          if (widget.forwardIcon != null)
            IconButton(
              icon: widget.forwardIcon!,
              onPressed: () {
                // Scroll 7 days forward, but not beyond the last index
                final targetIndex =
                    (_currentIndex + 7).clamp(0, _days.length - 1);

                // Scroll to the target index
                _controllerDay.scrollTo(
                  index: targetIndex,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                );

                // Update the current index
                setState(() {
                  _currentIndex = targetIndex;
                });
              },
            ),
        ],
      ),
    );
  }
}
