/// Abstraksi waktu agar logika bisnis tidak bergantung langsung pada DateTime.now()
/// dan mudah diuji secara deterministik di unit test.
abstract class Clock {
  DateTime now();
}

/// Implementasi Clock produksi yang memakai waktu perangkat.
class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

/// Implementasi Clock tetap untuk pengujian (Unit Test).
class FixedClock implements Clock {
  final DateTime fixedTime;

  const FixedClock(this.fixedTime);

  @override
  DateTime now() => fixedTime;
}
