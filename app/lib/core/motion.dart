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

/// Turns the city with a finger: it follows the drag, glides on when released
/// and settles into the nearest clean corner view.
class TurnMotion {
  static const home = -math.pi / 4;
  static const quarter = math.pi / 2;

  /// Radians for a drag across the whole screen on a phone and on a wide one.
  static const dragSlim = 2.7;
  static const dragWide = 4.0;

  final Spring _yaw = Spring(home);
  double _target = home;
  double _fingerSpeed = 0;
  bool _held = false;

  double get yaw => _yaw.value;

  /// Whether the city is still being turned or settling.
  bool get moving =>
      _held || (_target - yaw).abs() > 1e-4 || _yaw.velocity.abs() > 1e-3;

  void press() {
    _held = true;
    _fingerSpeed = 0;
    _target = yaw;
  }

  /// Moves by [fraction] of the screen width over [dt] seconds.
  void drag(double fraction, double dt, {required bool slim}) {
    final turn = fraction * (slim ? dragSlim : dragWide);
    _target += turn;
    _fingerSpeed += (turn / math.max(dt, 0.004) - _fingerSpeed) * 0.35;
  }

  /// Lets go. [stopped] means the finger rested before lifting.
  void release({bool stopped = false}) {
    _held = false;
    final speed = stopped ? 0.0 : _fingerSpeed.clamp(-7.0, 7.0);
    final landing = _target + speed * 0.42;
    _target = ((landing - home) / quarter).round() * quarter + home;
  }

  /// Turns at a steady [speed], for the speed test.
  void spin(double speed, double dt) {
    _yaw
      ..value += speed * dt
      ..velocity = speed;
    _target = yaw;
  }

  /// Looks straight from a corner, [quarters] turns away from the first view.
  void lookFrom(int quarters) {
    _yaw
      ..value = home + quarters * quarter
      ..velocity = 0;
    _target = yaw;
  }

  void step(double dt) {
    if (!_held) {
      _yaw.step(_target, 4.6, dt);
      return;
    }
    final before = yaw;
    _yaw.value += (_target - yaw) * (1 - math.exp(-dt * 26));
    if (dt > 0) {
      _yaw.velocity += ((yaw - before) / dt - _yaw.velocity) * 0.4;
    }
  }
}
