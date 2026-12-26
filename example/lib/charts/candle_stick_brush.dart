import 'package:graphify/graphify.dart';
import 'package:graphify_example/charts/data/dow_jones.dart';
import 'package:graphify_example/utils/helpers.dart';
import 'package:material_ui/material_ui.dart';

class CandleStickBrush extends StatelessWidget {
  const CandleStickBrush({super.key});

  static const upColor = '#00da3c';
  static const downColor = '#ec0000';

  @override
  Widget build(BuildContext context) {
    final dates = [for (final row in dowJones) row.first];
    final candles = [for (final row in dowJones) row.sublist(1)];
    final volumes = [
      for (final (i, [open as num, close as num, _, _, volume])
          in candles.indexed)
        [i, volume, if (open > close) 1 else -1],
    ];

    return GraphifyView(
      initialOptions: {
        'animation': false,
        'legend': const {
          'bottom': 10,
          'left': 'center',
          'data': ['Dow-Jones index', 'MA5', 'MA10', 'MA20', 'MA30'],
        },
        'tooltip': const {
          'trigger': 'axis',
          'axisPointer': {'type': 'cross'},
          'borderWidth': 1,
          'borderColor': '#ccc',
          'padding': 10,
          'textStyle': {'color': '#000'},
        },
        'axisPointer': const {
          'link': [
            {'xAxisIndex': 'all'},
          ],
          'label': {'backgroundColor': '#777'},
        },
        'toolbox': const {
          'feature': {
            'dataZoom': {'yAxisIndex': false},
            'brush': {
              'type': ['lineX', 'clear'],
            },
          },
        },
        'brush': const {
          'xAxisIndex': 'all',
          'brushLink': 'all',
          'outOfBrush': {'colorAlpha': 0.1},
        },
        'visualMap': const {
          'show': false,
          'seriesIndex': 5,
          'dimension': 2,
          'pieces': [
            {'value': 1, 'color': upColor},
            {'value': -1, 'color': downColor},
          ],
        },
        'grid': const [
          {'left': '10%', 'right': '8%', 'height': '50%'},
          {'left': '10%', 'right': '8%', 'top': '63%', 'height': '16%'},
        ],
        'xAxis': [
          {
            'type': 'category',
            'data': dates,
            'boundaryGap': false,
            'axisLine': const {'onZero': false},
            'splitLine': const {'show': false},
            'min': 'dataMin',
            'max': 'dataMax',
            'axisPointer': const {'z': 100},
          },
          {
            'type': 'category',
            'gridIndex': 1,
            'data': dates,
            'boundaryGap': false,
            'axisLine': const {'onZero': false},
            'axisTick': const {'show': false},
            'splitLine': const {'show': false},
            'axisLabel': const {'show': false},
            'min': 'dataMin',
            'max': 'dataMax',
          },
        ],
        'yAxis': const [
          {
            'scale': true,
            'splitArea': {'show': true},
          },
          {
            'scale': true,
            'gridIndex': 1,
            'splitNumber': 2,
            'axisLabel': {'show': false},
            'axisLine': {'show': false},
            'axisTick': {'show': false},
            'splitLine': {'show': false},
          },
        ],
        'dataZoom': const [
          {
            'type': 'inside',
            'xAxisIndex': [0, 1],
            'start': 98,
            'end': 100,
          },
          {
            'show': true,
            'xAxisIndex': [0, 1],
            'type': 'slider',
            'top': '85%',
            'start': 98,
            'end': 100,
          },
        ],
        'series': [
          {
            'name': 'Dow-Jones index',
            'type': 'candlestick',
            'data': candles,
            'itemStyle': const {'color': upColor, 'color0': downColor},
          },
          for (final days in const [5, 10, 20, 30])
            movingAverage(candles, days, fractionDigits: 3),
          {
            'name': 'Volume',
            'type': 'bar',
            'xAxisIndex': 1,
            'yAxisIndex': 1,
            'data': volumes,
          },
        ],
      },
    );
  }
}
