/// How far along a change is after a share of its time, as a curve through
/// (0, 0), two handles and (1, 1). The concept's page moves this way.
class Pace {
  const Pace(this.x1, this.y1, this.x2, this.y2);

  /// Starts quickly and arrives gently.
  static const ease = Pace(0.25, 0.1, 0.25, 1);

  /// Almost there at once, then settles.
  static const slide = Pace(0.2, 0.9, 0.25, 1);

  final double x1, y1, x2, y2;

  double at(double share) {
    if (share <= 0) return 0;
    if (share >= 1) return 1;
    var (low, high) = (0.0, 1.0);
    for (var i = 0; i < 24; i++) {
      final middle = (low + high) / 2;
      _along(middle, x1, x2) < share ? low = middle : high = middle;
    }
    return _along((low + high) / 2, y1, y2);
  }

  static double _along(double t, double a, double b) {
    final rest = 1 - t;
    return 3 * rest * rest * t * a + 3 * rest * t * t * b + t * t * t;
  }
}

/// A few numbers on their way to new ones, over a set time.
class Glide {
  Glide(this._to, {required this.seconds, this.pace = Pace.ease}) : _from = _to;

  final double seconds;
  final Pace pace;
  List<double> _from, _to;
  double _since = double.infinity;

  bool get moving => _since < seconds;

  List<double> get values {
    if (!moving) return _to;
    final share = pace.at(_since / seconds);
    return [
      for (final (i, from) in _from.indexed) from + (_to[i] - from) * share,
    ];
  }

  /// Heads for [target] from wherever it is now.
  void to(List<double> target) {
    _from = values;
    _to = target;
    _since = 0;
  }

  void step(double dt) => _since += dt;
}
