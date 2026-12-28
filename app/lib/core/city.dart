import 'cities/kolkata.dart';
import 'city_model.dart';
import 'mover.dart';
import 'spot.dart';
import 'time_of_day.dart';

/// A city the app can show.
class City {
  const City._({
    required this.name,
    required this.tagline,
    required this.colors,
    required this.build,
    required this.movers,
    required this.spots,
  });

  static final kolkata = City._(
    name: 'Kolkata',
    tagline: 'Trams, yellow taxis and slow evenings by the Hooghly',
    colors: Kolkata.colors,
    build: Kolkata.build,
    movers: Kolkata.movers,
    spots: Kolkata.spots,
  );

  final String name, tagline;
  final CityColors colors;

  /// Slow, so it runs away from the screen's own thread.
  final CityModel Function() build;
  final List<Mover> Function() movers;

  /// The buildings that answer a tap.
  final List<Spot> spots;
}
