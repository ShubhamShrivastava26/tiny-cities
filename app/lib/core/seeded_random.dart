/// The concept's repeatable random numbers. Layouts only match when the same
/// seed is asked in the same order.
class SeededRandom {
  SeededRandom([this._state = 7]);

  /// The seed the concept gives a city, from its identifier.
  SeededRandom.forCity(String id) : this(id.length * 977 + id.codeUnitAt(0));

  int _state;

  /// The next number from 0 up to 1.
  double next() => (_state = _state * 16807 % 2147483647) / 2147483647;

  double between(double a, double b) => a + next() * (b - a);
}
