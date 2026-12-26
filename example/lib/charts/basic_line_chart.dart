import 'package:graphify_example/utils/helpers.dart';
import 'package:graphify_example/utils/live_chart.dart';
import 'package:material_ui/material_ui.dart';

class BasicLineChart extends StatelessWidget {
  const BasicLineChart({super.key});

  @override
  Widget build(BuildContext context) {
    return LiveChart(
      nextSeries: () => [
        {'data': randomData(7, 300)},
      ],
      onConsoleMessage: (message) => debugPrint('[ERROR] $message'),
      initialOptions: const {
        'backgroundColor': 'transparent',
        'xAxis': {
          'type': 'category',
          'data': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
        },
        'yAxis': {'type': 'value'},
        'series': [
          {
            'data': [150, 230, 224, 218, 135, 147, 260],
            'type': 'line',
          },
        ],
      },
    );
  }
}
