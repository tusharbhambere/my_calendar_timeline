import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

/// A keyboard-accessible day cell with an optional bounded event indicator.
class DayItem extends StatelessWidget {
  const new({
    required this.dayNumber,
    required this.shortName,
    required this.onTap,
    required this.height,
    required this.width,
    required this.shrinkHeight,
    required this.shrinkWidth,
    required this.fontSize,
    required this.shrinkFontSize,
    required this.dayNameFontSize,
    required this.shrinkDayNameFontSize,
    this.isSelected = false,
    this.dayColor,
    this.activeDayColor,
    this.activeDayBackgroundColor,
    this.available = true,
    this.dotsColor,
    this.dayNameColor,
    this.shrink = false,
    this.semanticLabel,
    this.eventCount = 0,
    super.key,
  });

  final int dayNumber;
  final String shortName;
  final bool isSelected;
  final VoidCallback onTap;
  final Color? dayColor;
  final Color? activeDayColor;
  final Color? activeDayBackgroundColor;
  final bool available;
  final Color? dotsColor;
  final Color? dayNameColor;
  final double height;
  final double width;
  final double shrinkHeight;
  final double shrinkWidth;
  final double fontSize;
  final double shrinkFontSize;
  final double dayNameFontSize;
  final double shrinkDayNameFontSize;
  final bool shrink;
  final String? semanticLabel;

  /// Number of events; at most three dots are drawn. The full count is exposed
  /// as the semantic value for assistive technology.
  final int eventCount;

  static double minimumHeight(
    BuildContext context, {
    required double height,
    required double fontSize,
    required double dayNameFontSize,
  }) {
    final scaler = MediaQuery.textScalerOf(context);
    return math.max(
      math.max(48, height),
      scaler.scale(fontSize) * 1.2 + scaler.scale(dayNameFontSize) * 1.2 + 32,
    );
  }

  static double _textWidth(BuildContext context, String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: DefaultTextStyle.of(context).style.merge(style),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = isSelected
        ? activeDayColor ?? colors.onPrimary
        : dayColor ?? colors.onSurface;
    final effectiveFontSize = shrink ? shrinkFontSize : fontSize;
    final nameSize = shrink ? shrinkDayNameFontSize : dayNameFontSize;
    final cellHeight = minimumHeight(
      context,
      height: shrink ? shrinkHeight : height,
      fontSize: effectiveFontSize,
      dayNameFontSize: nameSize,
    );
    final dayStyle = TextStyle(
      color: available ? foreground : foreground.withValues(alpha: 0.38),
      fontSize: effectiveFontSize,
      height: 1.2,
      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
    );
    final nameStyle = TextStyle(
      color: isSelected
          ? dayNameColor ?? foreground
          : foreground.withValues(alpha: available ? 1 : 0.38),
      fontSize: nameSize,
      height: 1.2,
      fontWeight: FontWeight.bold,
    );
    final number = MaterialLocalizations.of(context).formatDecimal(dayNumber);
    final double cellWidth = math.max(
      math.max(48, shrink ? shrinkWidth : width),
      math.max(
            _textWidth(context, number, dayStyle),
            _textWidth(context, shortName, nameStyle),
          ) +
          16,
    );
    return Semantics(
      container: true,
      button: true,
      selected: isSelected,
      enabled: available,
      label: semanticLabel ?? '$shortName $dayNumber',
      value: eventCount > 0
          ? MaterialLocalizations.of(context).formatDecimal(eventCount)
          : null,
      sortKey: OrdinalSortKey(dayNumber.toDouble()),
      onTap: available ? onTap : null,
      child: ExcludeSemantics(
        child: SizedBox(
          width: cellWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Material(
                type: MaterialType.transparency,
                child: InkWell(
                  borderRadius: BorderRadius.circular(100),
                  onTap: available ? onTap : null,
                  child: Container(
                    height: cellHeight,
                    width: cellWidth,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? activeDayBackgroundColor ?? colors.primary
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        if (isSelected)
                          _Dots(count: 2, color: dotsColor ?? foreground),
                        Text(number, style: dayStyle),
                        Text(shortName, style: nameStyle),
                      ],
                    ),
                  ),
                ),
              ),
              if (eventCount > 0)
                Padding(
                  padding: const EdgeInsets.only(top: 5),
                  child: _Dots(
                    count: math.min(eventCount, 3),
                    color: dotsColor ?? colors.primary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Dots extends StatelessWidget {
  const new({required this.count, required this.color});
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var index = 0; index < count; index++)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
    ],
  );
}
