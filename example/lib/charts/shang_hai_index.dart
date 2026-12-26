import 'package:graphify/graphify.dart';
import 'package:graphify_example/charts/data/shanghai_index.dart';
import 'package:graphify_example/utils/helpers.dart';
import 'package:material_ui/material_ui.dart';

class ShangHaiIndex extends StatelessWidget {
  const ShangHaiIndex({super.key});

  static const upColor = '#ec0000';
  static const upBorderColor = '#8A0000';
  static const downColor = '#00da3c';
  static const downBorderColor = '#008F28';

  @override
  Widget build(BuildContext context) {
    final candles = [for (final row in shanghaiIndex) row.sublist(1)];

    return GraphifyView(
      initialOptions: {
        'title': const {'text': '上证指数', 'left': 0},
        'tooltip': const {
          'trigger': 'axis',
          'axisPointer': {'type': 'cross'},
        },
        'legend': const {
          'data': ['日K', 'MA5', 'MA10', 'MA20', 'MA30'],
        },
        'grid': const {'left': '10%', 'right': '10%', 'bottom': '15%'},
        'xAxis': const {
          'type': 'category',
          'data': <dynamic>[],
          'boundaryGap': false,
          'axisLine': {'onZero': false},
          'splitLine': {'show': false},
          'min': 'dataMin',
          'max': 'dataMax',
        },
        'yAxis': const {
          'scale': true,
          'splitArea': {'show': true},
        },
        'dataZoom': const [
          {'type': 'inside', 'start': 50, 'end': 100},
          {
            'show': true,
            'type': 'slider',
            'top': '90%',
            'start': 50,
            'end': 100,
          },
        ],
        'series': [
          {
            'name': '日K',
            'type': 'candlestick',
            'data': candles,
            'itemStyle': const {
              'color': upColor,
              'color0': downColor,
              'borderColor': upBorderColor,
              'borderColor0': downBorderColor,
            },
            'markPoint': const {
              'label': <String, dynamic>{},
              'data': [
                {
                  'name': 'Mark',
                  'coord': ['2013/5/31', 2300],
                  'value': 2300,
                  'itemStyle': {'color': 'rgb(41,60,85)'},
                },
                {'name': 'highest value', 'type': 'max', 'valueDim': 'highest'},
                {'name': 'lowest value', 'type': 'min', 'valueDim': 'lowest'},
                {
                  'name': 'average value on close',
                  'type': 'average',
                  'valueDim': 'close',
                },
              ],
            },
            'markLine': const {
              'symbol': ['none', 'none'],
              'data': [
                [
                  {
                    'name': 'from lowest to highest',
                    'type': 'min',
                    'valueDim': 'lowest',
                    'symbol': 'circle',
                    'symbolSize': 10,
                    'label': {'show': false},
                    'emphasis': {
                      'label': {'show': false},
                    },
                  },
                  {
                    'type': 'max',
                    'valueDim': 'highest',
                    'symbol': 'circle',
                    'symbolSize': 10,
                    'label': {'show': false},
                    'emphasis': {
                      'label': {'show': false},
                    },
                  },
                ],
                {
                  'name': 'min line on close',
                  'type': 'min',
                  'valueDim': 'close',
                },
                {
                  'name': 'max line on close',
                  'type': 'max',
                  'valueDim': 'close',
                },
              ],
            },
          },
          for (final days in const [5, 10, 20, 30])
            movingAverage(candles, days),
        ],
      },
    );
  }
}
