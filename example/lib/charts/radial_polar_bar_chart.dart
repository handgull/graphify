import 'package:graphify_example/utils/helpers.dart';
import 'package:graphify_example/utils/live_chart.dart';
import 'package:material_ui/material_ui.dart';

class RadialPolarBarChart extends StatelessWidget {
  const RadialPolarBarChart({super.key});

  @override
  Widget build(BuildContext context) {
    return LiveChart(
      nextSeries: () => [
        {'data': randomData(4, 4)},
      ],
      initialOptions: const {
        'title': [
          {'text': 'Radial Polar Bar Label Position (middle)'},
        ],
        'polar': {
          'radius': [30, '80%'],
        },
        'radiusAxis': {'max': 4},
        'angleAxis': {
          'type': 'category',
          'data': ['a', 'b', 'c', 'd'],
          'startAngle': 75,
        },
        'tooltip': <String, dynamic>{},
        'series': {
          'type': 'bar',
          'data': [2, 1.2, 2.4, 3.6],
          'coordinateSystem': 'polar',
          'label': {
            'show': true,
            'position': 'middle',
            'formatter': '{b}: {c}',
          },
        },
        'animation': false,
      },
    );
  }
}
