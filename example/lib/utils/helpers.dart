import 'dart:math';

class Helper {
  static final _random = Random();

  static List<int> randomData(int length, [int? maxValue]) =>
      List.generate(length, (_) => _random.nextInt(maxValue ?? 1000));
}
