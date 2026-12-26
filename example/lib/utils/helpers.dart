import 'dart:convert';
import 'dart:math';

final _random = Random();

List<int> randomData(int length, int max) =>
    List.generate(length, (_) => _random.nextInt(max));

List<T> decodeList<T>(String json) => (jsonDecode(json) as List).cast();

const blueToRed = [
  '#313695',
  '#4575b4',
  '#74add1',
  '#abd9e9',
  '#e0f3f8',
  '#ffffbf',
  '#fee090',
  '#fdae61',
  '#f46d43',
  '#d73027',
  '#a50026',
];

/// The [days]-day moving average of the closes of [candles], as a line series.
Map<String, dynamic> movingAverage(
  List<List<dynamic>> candles,
  int days, {
  int? fractionDigits,
}) {
  num average(int end) {
    final closes = [
      for (var i = end; i > end - days; i--) candles[i][1] as num,
    ];
    final value = closes.reduce((a, b) => a + b) / days;
    return fractionDigits == null
        ? value
        : num.parse(value.toStringAsFixed(fractionDigits));
  }

  return {
    'name': 'MA$days',
    'type': 'line',
    'data': [
      for (var i = 0; i < candles.length; i++)
        if (i < days) '-' else average(i),
    ],
    'smooth': true,
    'lineStyle': const {'opacity': 0.5},
  };
}
