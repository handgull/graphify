import 'package:graphify/graphify.dart';
import 'package:material_ui/material_ui.dart';

class ChartClick extends StatefulWidget {
  const ChartClick({super.key});

  @override
  State<ChartClick> createState() => _ChartClickState();
}

class _ChartClickState extends State<ChartClick> {
  final controller = GraphifyController();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: StreamBuilder(
            stream: controller.chartClickedEvent,
            builder: (context, snapshot) => Text(switch (snapshot.data) {
              {'name': final name, 'value': final value} => '$name: $value',
              _ => 'Tap a bar',
            }),
          ),
        ),
        Expanded(
          child: GraphifyView(
            controller: controller,
            initialOptions: const {
              'backgroundColor': 'transparent',
              'xAxis': {
                'type': 'category',
                'data': ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
              },
              'yAxis': {'type': 'value'},
              'series': [
                {
                  'type': 'bar',
                  'data': [120, 200, 150, 80, 70],
                },
              ],
            },
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }
}
