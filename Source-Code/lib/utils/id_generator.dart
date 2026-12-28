import 'dart:math';

/// Generates lightweight unique string identifiers for local models.
class IdGenerator {
  IdGenerator._();

  static final Random _random = Random();

  static String generate() {
    final timestamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
    final suffix = _random.nextInt(1 << 20).toRadixString(36);
    return '$timestamp-$suffix';
  }
}
