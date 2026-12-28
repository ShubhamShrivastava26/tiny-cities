import 'cities/kit_city.dart';
import 'cities/kolkata.dart';
import 'cities/speed_city.dart';
import 'city_model.dart';
import 'mover.dart';
import 'time_of_day.dart';

/// A city the app can show.
class City {
  const City._(this.colors, this.build, this.movers);

  /// The building kit on Kolkata's slab.
  static const kit = City._(Kolkata.colors, KitCity.build, KitCity.movers);

  /// The heavy city of the speed test.
  static const speed = City._(
    Kolkata.colors,
    SpeedCity.build,
    SpeedCity.movers,
  );

  final CityColors colors;

  /// Slow, so it runs away from the screen's own thread.
  final CityModel Function() build;
  final List<Mover> Function() movers;
}
