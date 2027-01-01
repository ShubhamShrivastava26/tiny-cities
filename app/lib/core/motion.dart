import 'dart:math' as math;

/// Starts and stops gently, for [t] from 0 to 1.
double ease(double t) => t * t * t * (t * (6 * t - 15) + 10);

/// Goes from 0 to 1 and back every [period] seconds, waiting a share [hold] of
/// it at each end.
double shuttle(double time, double period, [double hold = 0.08]) {
  final u = time / period % 1;
  final travel = 0.5 - hold;
  if (u < travel) return ease(u / travel);
  if (u < 0.5) return 1;
  if (u < 1 - hold) return 1 - ease((u - 0.5) / travel);
  return 0;
}

/// A critically damped spring, exact for any frame time.
class Spring {
  Spring(this.value, {this.velocity = 0});

  double value;
  double velocity;

  /// Moves towards [target]. A higher [frequency] arrives sooner.
  void step(double target, double frequency, double dt) {
    final offset = value - target;
    final g = (velocity + frequency * offset) * dt;
    final decay = math.exp(-frequency * dt);
    value = target + (offset + g) * decay;
    velocity = (velocity - frequency * g) * decay;
  }
}

/// Everything a hand can do to the city, as the concept does it.
///
/// One finger turns it: the city follows, glides on when let go and settles
/// into the nearest clean corner view. Two fingers or a double tap zoom, and
/// once zoomed in, dragging up and down slides the view.
class CityMotion {
  static const home = -math.pi / 4;
  static const quarter = math.pi / 2;

  static const minZoom = 0.92, maxZoom = 3.4, tapZoom = 2.1;

  /// Above this zoom a finger also slides the view.
  static const _slidesFrom = 1.08;

  /// Below this zoom the city settles into a corner view.
  static const _settlesBelow = 1.35;

  /// How far a finger may wander and still be tapping.
  static const _tapSlop = 7.0;
  static const _doubleTap = 0.29;

  final Spring _yaw = Spring(home), _zoom = Spring(1);
  final Spring _shift = Spring(0), _tilt = Spring(0);
  double _yawTarget = home, _zoomTarget = 1, _shiftTarget = 0, _tiltTarget = 0;

  /// How quickly the city turns to its target. Slower until it is first
  /// touched.
  double _pace = 3.4;

  final Map<int, (double, double)> _fingers = {};
  double _fingerSpeed = 0;
  double _wandered = 0;
  double _pinch = 0;
  double _lastMove = 0;
  double _lastTap = double.negativeInfinity;

  double _width = 1, _height = 1;

  double get yaw => _yaw.value;
  double get zoom => _zoom.value;

  /// How far the view has slid towards the front of the room.
  double get shift => _shift.value;

  /// Radians the camera is raised above its usual angle, by a mouse only.
  double get tilt => _tilt.value;

  /// Whether a finger has moved far enough to have found out how this works.
  bool get discovered => _discovered;
  bool _discovered = false;

  /// The size of the screen the fingers move on.
  void resize(double width, double height) {
    _width = width;
    _height = height;
  }

  bool get _slim => _width / _height < 0.8;

  /// Starts a little to the side of wherever it is, and turns into the first
  /// view. Any zoom is gone at once, so only do this while nothing shows.
  void open() {
    _yaw.value -= 0.5;
    _yawTarget = home;
    _fingerSpeed = 0;
    _zoom.value = _zoomTarget = 1;
    _shift.value = _shiftTarget = 0;
  }

  /// A [finger] lands. Times are in seconds, from any fixed moment.
  void press(int finger, double x, double y, double time) {
    _fingers[finger] = (x, y);
    // A second finger is never a tap.
    _wandered = _fingers.length == 1 ? 0 : 99;
    _pinch = 0;
    _fingerSpeed = 0;
    _yawTarget = yaw;
    _lastMove = time;
  }

  void move(int finger, double x, double y, double time, {bool mouse = false}) {
    final before = _fingers[finger];
    if (before == null) return;
    final dx = x - before.$1, dy = y - before.$2;
    _fingers[finger] = (x, y);
    _wandered += math.sqrt(dx * dx + dy * dy);
    if (_wandered > 6) _discovered = true;
    if (_fingers.length > 1) {
      final [a, b, ...] = _fingers.values.toList();
      final (px, py) = (a.$1 - b.$1, a.$2 - b.$2);
      final spread = math.sqrt(px * px + py * py);
      if (_pinch > 0) zoomBy(spread / _pinch);
      _pinch = spread;
      return;
    }
    final dt = math.max(0.004, time - _lastMove);
    _lastMove = time;
    final turn = dx / _width * (_slim ? 2.7 : 4) / math.sqrt(zoom);
    _yawTarget += turn;
    _fingerSpeed += (turn / dt - _fingerSpeed) * 0.35;
    if (_zoomTarget > _slidesFrom) {
      _shiftTarget = (_shiftTarget - dy / _height * 44 / zoom).clamp(-15, 15);
    } else if (mouse) {
      _tiltTarget = (_tiltTarget + dy * 0.0011).clamp(-0.16, 0.22);
    }
  }

  /// A [finger] lifts, or is taken over by something else when [cancelled].
  /// Returns whether it was a single tap.
  bool release(int finger, double time, {bool cancelled = false}) {
    if (_fingers.remove(finger) == null) return false;
    _tiltTarget = 0;
    // A finger that rested before lifting does not throw the city.
    if (time - _lastMove > 0.08) _fingerSpeed = 0;
    _fingerSpeed = _fingerSpeed.clamp(-7, 7);
    if (_fingers.isEmpty) {
      _pace = 4.6;
      if (_zoomTarget < _settlesBelow) {
        _settle(_yawTarget + _fingerSpeed * 0.42);
      } else {
        _yawTarget += _fingerSpeed * 0.3;
      }
    }
    if (cancelled || _wandered > _tapSlop) return false;
    if (time - _lastTap < _doubleTap) {
      _zoomTo(_zoomTarget > 1.3 ? 1 : tapZoom);
      _lastTap = double.negativeInfinity;
      return false;
    }
    _lastTap = time;
    return true;
  }

  void zoomBy(double factor) => _zoomTo(_zoomTarget * factor);

  /// Turns to the next corner view, for the arrow keys.
  void turnBy(int quarters) {
    _yawTarget += quarters * quarter;
    _pace = 4.6;
    _discovered = true;
  }

  /// Turns at a steady [speed], for the speed test.
  void spin(double speed, double dt) {
    _yaw
      ..value += speed * dt
      ..velocity = speed;
    _yawTarget = yaw;
  }

  /// Glides from wherever [spin] left it into a corner view.
  void rest() {
    _pace = 4.6;
    _settle(yaw);
  }

  /// Holds a fixed view, [quarters] turns away from the first.
  void holdView(int quarters, {double zoom = 1, double shift = 0}) {
    for (final (spring, value) in [
      (_yaw, _yawTarget = home + quarters * quarter),
      (_zoom, _zoomTarget = zoom),
      (_shift, _shiftTarget = shift),
    ]) {
      spring
        ..value = value
        ..velocity = 0;
    }
  }

  void step(double dt) {
    if (_fingers.isEmpty) {
      _yaw.step(_yawTarget, _pace, dt);
    } else {
      final before = yaw;
      _yaw.value += (_yawTarget - yaw) * (1 - math.exp(-dt * 26));
      if (dt > 0) {
        _yaw.velocity += ((yaw - before) / dt - _yaw.velocity) * 0.4;
      }
    }
    _zoom.step(_zoomTarget, 9, dt);
    _shift.step(_shiftTarget, 10, dt);
    _tilt.step(_tiltTarget, _tiltTarget == 0 ? 6 : 14, dt);
  }

  void _settle(double landing) =>
      _yawTarget = ((landing - home) / quarter).round() * quarter + home;

  void _zoomTo(double zoom) {
    _zoomTarget = zoom.clamp(minZoom, maxZoom);
    if (_zoomTarget < _slidesFrom) _shiftTarget = 0;
  }
}
