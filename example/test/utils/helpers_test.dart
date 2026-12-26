import 'package:flutter_test/flutter_test.dart';
import 'package:graphify_example/utils/helpers.dart';

void main() {
  group('[movingAverage]', () {
    test('averages the closes once enough days have passed', () {
      const candles = [
        [0, 1],
        [0, 2],
        [0, 3],
        [0, 5],
      ];

      expect(movingAverage(candles, 3)['data'], ['-', '-', '-', 10 / 3]);
      expect(movingAverage(candles, 3, fractionDigits: 3)['data'], [
        '-',
        '-',
        '-',
        3.333,
      ]);
    });
  });
}
