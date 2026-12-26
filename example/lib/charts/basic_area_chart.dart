import 'package:graphify/graphify.dart';
import 'package:graphify_example/utils/helpers.dart';
import 'package:graphify_example/utils/live_chart.dart';
import 'package:material_ui/material_ui.dart';

class BasicAreaChart extends StatelessWidget {
  const BasicAreaChart({super.key});

  @override
  Widget build(BuildContext context) {
    return LiveChart(
      nextSeries: () => [
        {'data': randomData(7, 300)},
      ],
      initialOptions: const {
        'xAxis': {
          'type': 'category',
          'boundaryGap': false,
          'data': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
        },
        'yAxis': {'type': 'value'},
        'tooltip': {'trigger': 'axis'},
        'series': [
          {
            'data': [150, 230, 224, 218, 135, 147, 260],
            'type': 'line',
            'smooth': true,
            'areaStyle': {
              'color': GraphifyLinearGradient(
                x: 0.1,
                y: 0.6,
                x2: 0.9,
                y2: 0.1,
                colorStops: [
                  GraphifyGradientColorStop(color: Colors.green, offset: 1),
                  GraphifyGradientColorStop(color: Colors.red, offset: .4),
                ],
              ),
            },
          },
        ],
      },
    );
  }
}
