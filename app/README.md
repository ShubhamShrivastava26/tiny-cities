# Tiny Cities app

The Flutter version of the browser concept, for Android, iOS and the web.

```bash
flutter test
flutter run --profile
```

Debug and profile builds have a speed test. Only trust its numbers from a
profile build on a real phone. To start it by itself on launch:

```bash
flutter run --profile --dart-define=AUTO_BENCH=true
```

Each run prints a line starting with `TINY_CITIES_RUN`.

To compare what each part of the picture costs, in about two minutes, add
`--dart-define=COMPARE_BENCH=true`.

`--dart-define=CHANGE_BENCH=true` only goes from city to city, to see whether
the memory in use grows. `--dart-define=CITY=Jaipur` picks the first city.

To compare with the concept, `--dart-define=FIXED_VIEWS=true` steps through
still views of the first city, and `--dart-define=FIXED_CHANGE=true` through
still moments of the change to the next one.
