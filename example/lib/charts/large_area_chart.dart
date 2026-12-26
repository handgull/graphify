import 'package:graphify_example/utils/helpers.dart';
import 'package:graphify_example/utils/live_chart.dart';
import 'package:material_ui/material_ui.dart';

class LargeAreaChart extends StatelessWidget {
  const LargeAreaChart({super.key});

  @override
  Widget build(BuildContext context) {
    return LiveChart(
      nextSeries: () => [
        {'data': randomData(1200, 3200)},
      ],
      initialOptions: {
        'tooltip': const {
          'trigger': 'axis',
          'position': "function (pt) { return [pt[0], '10%']; }",
        },
        'title': const {'left': 'center', 'text': 'Large Area Chart'},
        'toolbox': const {
          'feature': {
            'dataZoom': {'yAxisIndex': 'none'},
            'restore': <String, dynamic>{},
            'saveAsImage': <String, dynamic>{},
          },
        },
        'xAxis': const {'type': 'category', 'boundaryGap': false},
        'yAxis': const {
          'type': 'value',
          'boundaryGap': [0, '100%'],
        },
        'dataZoom': const [
          {'type': 'inside', 'start': 0, 'end': 10},
          {'start': 0, 'end': 10},
        ],
        'series': [
          {
            'name': 'Fake Data',
            'type': 'line',
            'symbol': 'none',
            'sampling': 'lttb',
            'itemStyle': const {'color': 'rgb(255, 70, 131)'},
            'areaStyle': const <String, dynamic>{},
            'data': randomData(1200, 3200),
          },
        ],
      },
    );
  }
}
