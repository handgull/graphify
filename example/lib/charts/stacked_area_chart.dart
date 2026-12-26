import 'package:graphify_example/utils/helpers.dart';
import 'package:graphify_example/utils/live_chart.dart';
import 'package:material_ui/material_ui.dart';

class StackedAreaChart extends StatelessWidget {
  const StackedAreaChart({super.key});

  @override
  Widget build(BuildContext context) {
    return LiveChart(
      nextSeries: () => List.generate(5, (_) => {'data': randomData(7, 300)}),
      initialOptions: {
        'title': const {'text': 'Stacked Area Chart'},
        'tooltip': const {
          'trigger': 'axis',
          'axisPointer': {
            'type': 'cross',
            'label': {'backgroundColor': '#6a7985'},
          },
        },
        'legend': const {
          'data': [
            'Email',
            'Union Ads',
            'Video Ads',
            'Direct',
            'Search Engine',
          ],
        },
        'toolbox': const {
          'feature': {'saveAsImage': <String, dynamic>{}},
        },
        'grid': const {
          'left': '3%',
          'right': '4%',
          'bottom': '3%',
          'containLabel': true,
        },
        'xAxis': const [
          {
            'type': 'category',
            'boundaryGap': false,
            'data': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
          },
        ],
        'yAxis': const [
          {'type': 'value'},
        ],
        'series': [
          for (final (name, data) in const [
            ('Email', [120, 132, 101, 134, 90, 230, 210]),
            ('Union Ads', [220, 182, 191, 234, 290, 330, 310]),
            ('Video Ads', [150, 232, 201, 154, 190, 330, 410]),
            ('Direct', [320, 332, 301, 334, 390, 330, 320]),
            ('Search Engine', [820, 932, 901, 934, 1290, 1330, 1320]),
          ])
            {
              'name': name,
              'type': 'line',
              'stack': 'Total',
              if (name == 'Search Engine')
                'label': const {'show': true, 'position': 'top'},
              'areaStyle': const <String, dynamic>{},
              'emphasis': const {'focus': 'series'},
              'data': data,
            },
        ],
      },
    );
  }
}
