# Tiny Cities app

The Flutter version of the browser concept, for Android, iOS and the web.

```bash
flutter test
flutter run --profile
```

The app currently opens the renderer test: a plain scene as heavy as the
busiest city, with a speed test. Only trust its numbers from a profile build on
a real phone. To start the test by itself on launch:

```bash
flutter run --profile --dart-define=AUTO_BENCH=true
```

Each run prints a line starting with `TINY_CITIES_RUN`.

To compare what each part of the picture costs, in about two minutes, add
`--dart-define=COMPARE_BENCH=true`.
