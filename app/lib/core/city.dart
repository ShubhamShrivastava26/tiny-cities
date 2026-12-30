import 'cities/jaipur.dart';
import 'cities/kolkata.dart';
import 'cities/mumbai.dart';
import 'cities/shimla.dart';
import 'city_model.dart';
import 'mover.dart';
import 'spot.dart';
import 'sun_box.dart';
import 'thread.dart';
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
    this.threads = const [],
    this.sunRadius = SunBox.slabRadius,
  });

  static final kolkata = City._(
    name: 'Kolkata',
    tagline: 'Trams, yellow taxis and slow evenings by the Hooghly',
    colors: Kolkata.colors,
    build: Kolkata.build,
    movers: Kolkata.movers,
    spots: Kolkata.spots,
  );

  static final jaipur = City._(
    name: 'Jaipur',
    tagline: 'Pink streets, a hill fort and a sky of kites',
    colors: Jaipur.colors,
    build: Jaipur.build,
    movers: Jaipur.movers,
    spots: Jaipur.spots,
    threads: Jaipur.threads,
    // The balloons float past the slab.
    sunRadius: 21,
  );

  static final mumbai = City._(
    name: 'Mumbai',
    tagline: 'Sea breeze, a curved bay and busy trains',
    colors: Mumbai.colors,
    build: Mumbai.build,
    movers: Mumbai.movers,
    spots: Mumbai.spots,
  );

  static final shimla = City._(
    name: 'Shimla',
    tagline: 'A toy train, tin roofs and fresh snow',
    colors: Shimla.colors,
    build: Shimla.build,
    movers: Shimla.movers,
    spots: Shimla.spots,
  );

  static final all = [kolkata, jaipur, mumbai, shimla];

  /// The city the app opens on. `--dart-define=CITY=Jaipur` picks another.
  static City get first => all.firstWhere(
    (city) => city.name == const String.fromEnvironment('CITY'),
    orElse: () => kolkata,
  );

  final String name, tagline;
  final CityColors colors;

  /// Slow, so it runs away from the screen's own thread.
  final CityModel Function() build;
  final List<Mover> Function() movers;

  /// The buildings that answer a tap.
  final List<Spot> spots;

  final List<Thread> threads;

  /// How far from the middle of the slab things cast a shadow.
  final double sunRadius;
}
