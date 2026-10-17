# Calendar Timeline 2.0 audit

Reviewed 17 October 2026 against Flutter 3.47.7 / Dart 3.13.5.

## Correctness fixes

| Finding | Resolution |
| --- | --- |
| Strict end comparisons omit single-day ranges and final January/year boundaries | Inclusive year/month counts and calendar-only day generation |
| Time-of-day and elapsed-day comparisons reject valid boundary dates or shift days across DST | Normalize year/month/day and construct consecutive calendar dates |
| Theme/dependency updates reset selection; date-bound updates can leave stale rows | Keep selection and browsing separate; update inputs explicitly |
| Year browsing assigns an unrelated day index and can highlight an unselected date | Highlight only the actual selected calendar date |
| Selection can become unavailable after a range or predicate update | Fall back to the validated initial date without a synthetic callback |
| Scroll arrows start at hardcoded indexes and ignore touch scrolling | Navigate from visible item positions and disable arrows at boundaries |
| Scroll sizing assumes full screen width and left-to-right layout | Use local constraints and directional padding; omit arrows below 144px |
| Last-item spacing can separate day content and markers or reveal a blank row | Extend only the final row while keeping the day cell and markers tightly sized |
| Locale assertions reject region tags, and formatting is repeatedly initialized | Initialize bundled locale data once per instance, resolve full locales, cache formatters, and fall back to English |

## Performance and interface changes

- Year/month ranges are indexed arithmetically and rendered lazily; no list of
  every year or month is allocated. Day generation is bounded by one month.
- Event indexing costs O(events) per widget update. Each built day performs an
  O(1) count lookup; no repeated filtering or per-day event-list allocation.
- At most three event dots are drawn per date. The full count remains in
  semantics, including when 10,000 events fall on one day.
- Cells support keyboard activation, selected/disabled semantics, full-date
  labels, visible weekdays, minimum 48px touch targets, dark/light color schemes,
  regional locales, and RTL. Text keeps the user's scale and cell widths are
  measured against the actual text instead of truncating weekday names.
- Scrolling respects reduced-motion settings. Deferred scrolling checks that
  the row is still mounted. Arrow position updates rebuild only the arrow.
- The example uses scrolling content at small heights, system themes, readable
  date labels, and explicit reset and display controls. Platform files now use
  current Flutter Gradle integration, an exported Android launcher activity,
  the iOS scene lifecycle with iOS 15 minimum, and the modern web bootstrap.

## Dependencies and migration

This is a breaking 2.0 upgrade: Flutter 3.47+, Dart 3.13+, standalone Material
imports/types, date-only callback values, validated constructor arguments, and
accessible minimum dimensions. See README.md for consumer migration.

Direct dependencies are current stable releases as checked on the audit date:
`material_ui` 1.7.0, `intl` 0.20.3, `scrollable_positioned_list` 0.3.8, and
`very_good_analysis` 11.0.0. The example adds `cupertino_icons` 2.0.0 and
`flutter_lints` 6.0.0. Root and example lockfiles are committed.

`material_color_utilities` 0.13.0 and test-only `test_api` 0.7.12 remain pinned
by Flutter. Their newer releases cannot resolve under this stable SDK; no
`dependency_overrides` hide the incompatibility.

The production dependency audit found no network client, telemetry, ads,
attribution, or device-identifier dependency in either shipping graph. The
root graph has 14 shipping packages; the example has 16. The skill's wrapper
uses `dart pub deps`, which this Flutter SDK rejects; the actual audit was run
with `flutter pub deps --json` and its same graph checker.

New dependencies `material_ui` and transitive `cupertino_ui` use BSD-3-Clause;
the example's `cupertino_icons` uses MIT. Notices remain in the resolved
packages and Flutter-generated license registry. The existing
`scrollable_positioned_list` imports legacy Material but uses no Material
components in the row implementation; no compatibility bridge is needed there.
Consumers mixing legacy Material widgets should use the documented bridge.

## Validation

- Strict static analysis, formatting, and locked dependency resolution.
- 53 package regression/arithmetic/accessibility tests and two example tests,
  including package execution with
  `TZ=America/New_York`.
- RTL at 80, 240, 320 and 1200 logical pixels, at 200% text scale, in regular
  and compact modes. Keyboard selection, disabled semantics, full date labels,
  region-tag locales, large event counts and lazy long ranges are covered.
- Android debug APK, web release build, and unsigned iOS release build.
- Chromium checks at mobile and desktop widths in light/dark themes, with no
  captured browser console errors. A debug web client also hot-reloaded with
  no captured runtime errors.
- CI pins Flutter via `.flutter-version`, verifies lockfiles, formatting,
  analysis and tests, and builds the web and Android examples.

Builds and widget tests do not establish physical-device frame timings or
TalkBack/VoiceOver behavior. No physical phone was connected. Device profiling,
manual assistive-technology checks, and signed store deployment remain outside
this verification; no claim of universal bug absence or measured FPS is made.
