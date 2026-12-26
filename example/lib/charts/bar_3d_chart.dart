import 'package:graphify_example/utils/helpers.dart';
import 'package:graphify_example/utils/live_chart.dart';
import 'package:material_ui/material_ui.dart';

class Bar3dChart extends StatelessWidget {
  const Bar3dChart({super.key});

  @override
  Widget build(BuildContext context) {
    return LiveChart(
      nextSeries: () => [
        {
          'data': [
            for (final value in randomData(10, 10)) [value, value, value],
          ],
        },
      ],
      initialOptions: {
        'visualMap': const {
          'show': false,
          'min': 2,
          'max': 6,
          'inRange': {'color': blueToRed},
        },
        'xAxis3D': const {'type': 'value'},
        'yAxis3D': const {'type': 'value'},
        'zAxis3D': const {'type': 'value', 'max': 10, 'min': 0},
        'grid3D': const {
          'axisLine': {
            'lineStyle': {'color': '#fff'},
          },
          'axisPointer': {
            'lineStyle': {'color': '#fff'},
          },
          'viewControl': <String, dynamic>{},
          'light': {
            'main': {'shadow': true, 'quality': 'ultra', 'intensity': 1.5},
          },
        },
        'series': [
          {
            'type': 'bar3D',
            'data': [
              for (var i = 1; i <= 10; i++) [i, i, i],
            ],
            'shading': 'lambert',
          },
        ],
      },
    );
  }
}
