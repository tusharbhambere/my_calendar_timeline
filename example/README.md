# Calendar Timeline example

Use Flutter 3.47.7 (Dart 3.13.5), then run:

```sh
flutter pub get
flutter run -d chrome
```

Select a date, browse the month/year rows with touch or the arrows, toggle the
compact/year controls, and use **Back to today** to reset both selection and
browsing. The app follows the system light/dark theme and scrolls on small
screens or at large text sizes. Event dots represent the sample event dates.

```sh
flutter test
flutter build web --release
flutter build apk --debug
flutter build ios --release --no-codesign
```

The Android template uses SDK-managed compile/target/minimum versions. The iOS
example requires iOS 15+; deploying to a device requires your own signing setup.
