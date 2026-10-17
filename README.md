# Calendar Timeline

A horizontal Flutter date picker with month and optional year navigation,
customizable day cells, event dots, keyboard interaction, and RTL support.

## Requirements and migration

Version 2 requires **Flutter 3.47+ and Dart 3.13+** and uses the standalone
[`material_ui`](https://pub.dev/packages/material_ui) library. The tested SDK is
Flutter **3.47.7 / Dart 3.13.5** (recorded in `.flutter-version`).

Replace `package:flutter/material.dart` imports in your app with
`package:material_ui/material_ui.dart`. Use the new `MaterialApp`, `ThemeData`,
and `GlobalMaterialLocalizations.delegates`. If other dependencies still create
legacy Material widgets, follow the package's migration guide to add a
`MaterialUiCompatibilityBridge` around those subtrees.

```yaml
dependencies:
  material_ui: ^1.7.0
  calendar_timeline:
    git:
      url: https://github.com/tusharbhambere/my_calendar_timeline.git
      ref: main
```

```dart
import 'package:calendar_timeline/calendar_timeline.dart';
import 'package:material_ui/material_ui.dart';

MaterialApp(
  localizationsDelegates: GlobalMaterialLocalizations.delegates,
  supportedLocales: const [Locale('en'), Locale('es'), Locale('ar')],
  home: Scaffold(
    body: CalendarTimeline(
      initialDate: DateTime(2026, 10, 17),
      firstDate: DateTime(2026),
      lastDate: DateTime(2027, 12, 31),
      onDateSelected: (date) {
        // Store the selected date in your application's state.
      },
      showYears: true,
      backIcon: const BackButtonIcon(),
      forwardIcon: const Icon(Icons.arrow_forward),
      isContainDots: [DateTime(2026, 10, 19)],
    ),
  ),
)
```

## Behavior

- `firstDate` and `lastDate` are **inclusive**. Times are discarded using the
  input's year, month and day, without converting its time zone. Callbacks return
  local calendar dates at midnight. This avoids elapsed-hour/DST arithmetic.
- `initialDate` must be in range and satisfy `selectableDayPredicate`. Invalid
  ranges, dates, or non-positive/non-finite sizes throw `ArgumentError` in both
  debug and release builds.
- Changing `initialDate` selects and reveals that date. Parent rebuilds with the
  same input preserve the current selection and browsed month. Browsing months
  or years does not select a day or invoke the callback. To explicitly reset
  browsing to an unchanged input, provide a new widget key.
- Range and predicate changes update the visible dates. If the current selection
  becomes invalid, it returns to the valid `initialDate` without a callback.
- Every enabled day supports touch, keyboard activation and selected/disabled
  screen-reader semantics. Full localized dates are announced; weekday names
  remain visible. Event counts are exposed as the day node's semantic value.
- Duplicate entries in `isContainDots` count as separate events. At most three
  event dots are drawn per day, keeping layout bounded for large counts.
- `locale` controls date labels, accepts region tags such as `es-ES`, and defaults
  to the app's full locale. Unsupported locales fall back to English. Locale
  symbols are initialized internally. App localization delegates control tooltips,
  numeral formatting, and text direction.
- `leftMargin` is retained for compatibility and means the **leading** inset in
  both LTR and RTL layouts. Cells are at least 48 logical pixels; configured sizes
  are minimums and grow to accommodate text scaling. Give the widget bounded
  horizontal space, for example with `Expanded` when placing it inside a `Row`.

## Configuration

| Property | Purpose |
| --- | --- |
| `initialDate`, `firstDate`, `lastDate` | Selected input and inclusive calendar bounds |
| `onDateSelected` | Called when an enabled day is activated |
| `selectableDayPredicate` | Disable individual dates |
| `showYears` | Display a separate year selector (default `false`) |
| `locale` | Date-label locale, defaulting to the app locale |
| `leftMargin` | Leading list inset (default `0`) |
| `backIcon`, `forwardIcon` | Optional scroll controls; neither changes selection |
| `monthHeight` | Minimum month-row height; accessible content can require more |
| `monthColor` | Unselected month and year text |
| `dayColor` | Unselected day text |
| `activeDayColor`, `activeBackgroundDayColor` | Selected-day foreground and background |
| `dayNameColor` | Selected weekday text |
| `dotsColor` | Selection dots and event indicators |
| `isContainDots` | Event dates, including duplicate dates for multiple events |
| `height`, `width` | Minimum regular day-cell dimensions |
| `fontSize`, `dayNameFontSize` | Regular day-number and weekday font sizes |
| `shrink` | Use compact dimensions and typography |
| `shrinkHeight`, `shrinkWidth` | Minimum compact day-cell dimensions |
| `shrinkFontSize`, `shrinkDayNameFontSize` | Compact typography |

Colors default to the host Material color scheme, including dark mode. When
customizing selected colors, choose a foreground/background pair with sufficient
contrast.

## Example and checks

```sh
flutter pub get
cd example
flutter pub get
flutter run -d chrome
```

The example supports the system light/dark theme, a year selector toggle,
compact mode, event dates, and a reset-to-today action. Its Android project uses
the Flutter 3.47.7 Gradle template; its iOS example targets iOS 15+.

From the repository root:

```sh
dart format --output=none --set-exit-if-changed lib test example/lib example/test
flutter analyze --fatal-infos
flutter test
(cd example && flutter test && flutter build web --release)
```

CI runs these checks and builds the Android debug example using `.flutter-version`.
See [AUDIT.md](AUDIT.md) for fixes, validation, dependency notes, and remaining
hardware validation limits.
