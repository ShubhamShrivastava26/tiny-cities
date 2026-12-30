import 'dart:math' as math;

/// A move, turn and scale in space.
class Affine {
  const Affine._(this._m);

  /// Scales, then turns about z, y and x, then moves to ([x], [y], [z]).
  factory Affine.place(
    double x,
    double y,
    double z, {
    double pitch = 0,
    double turn = 0,
    double roll = 0,
    double scaleX = 1,
    double scaleY = 1,
    double scaleZ = 1,
  }) {
    final a = math.cos(pitch), b = math.sin(pitch);
    final c = math.cos(turn), d = math.sin(turn);
    final e = math.cos(roll), f = math.sin(roll);
    return Affine._([
      c * e * scaleX, -c * f * scaleY, d * scaleZ, x, //
      (a * f + b * e * d) * scaleX, (a * e - b * f * d) * scaleY,
      -b * c * scaleZ, y, //
      (b * f - a * e * d) * scaleX, (b * e + a * f * d) * scaleY,
      a * c * scaleZ, z, //
    ]);
  }

  /// [place] with one [scale] for every axis.
  factory Affine.sized(
    double x,
    double y,
    double z,
    double scale, {
    double pitch = 0,
    double turn = 0,
    double roll = 0,
  }) => Affine.place(
    x,
    y,
    z,
    pitch: pitch,
    turn: turn,
    roll: roll,
    scaleX: scale,
    scaleY: scale,
    scaleZ: scale,
  );

  /// Lays the x, y and z axes along any three directions, from [origin].
  factory Affine.axes(
    (double, double, double) x,
    (double, double, double) y,
    (double, double, double) z,
    (double, double, double) origin,
  ) => Affine._([
    x.$1, y.$1, z.$1, origin.$1, //
    x.$2, y.$2, z.$2, origin.$2, //
    x.$3, y.$3, z.$3, origin.$3, //
  ]);

  static const identity = Affine._([1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0]);

  /// Shrinks everything to nothing, to hide it.
  static const nowhere = Affine._([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);

  /// Three rows of four.
  final List<double> _m;

  Affine operator *(Affine o) => Affine._([
    for (var r = 0; r < 12; r += 4)
      for (var c = 0; c < 4; c++)
        _m[r] * o._m[c] +
            _m[r + 1] * o._m[c + 4] +
            _m[r + 2] * o._m[c + 8] +
            (c == 3 ? _m[r + 3] : 0),
  ]);

  /// Four columns of four, as the renderer takes them.
  List<double> get columns => [
    for (var c = 0; c < 4; c++) ...[_m[c], _m[c + 4], _m[c + 8], c < 3 ? 0 : 1],
  ];

  (double, double, double) point(double x, double y, double z) => (
    _m[0] * x + _m[1] * y + _m[2] * z + _m[3],
    _m[4] * x + _m[5] * y + _m[6] * z + _m[7],
    _m[8] * x + _m[9] * y + _m[10] * z + _m[11],
  );

  /// Turns and scales a direction, and makes it one unit long.
  (double, double, double) direction(double x, double y, double z) {
    final a = _m[0] * x + _m[1] * y + _m[2] * z;
    final b = _m[4] * x + _m[5] * y + _m[6] * z;
    final c = _m[8] * x + _m[9] * y + _m[10] * z;
    final l = math.sqrt(a * a + b * b + c * c);
    return l == 0 ? (0, 0, 0) : (a / l, b / l, c / l);
  }
}
