import 'package:graphify/graphify.dart';
import 'package:graphify_example/charts/data/webkit_dep.dart';
import 'package:material_ui/material_ui.dart';

class GraphWebkitDep extends StatelessWidget {
  const GraphWebkitDep({super.key});

  @override
  Widget build(BuildContext context) {
    return GraphifyView(
      initialOptions: {
        'legend': const {
          'data': ['HTMLElement', 'WebGL', 'SVG', 'CSS', 'Other'],
        },
        'series': [
          {
            'type': 'graph',
            'layout': 'force',
            'animation': false,
            'label': const {'position': 'right', 'formatter': '{b}'},
            'draggable': true,
            'data': [
              for (final (id, node) in webkitNodes.indexed) {...node, 'id': id},
            ],
            'categories': webkitCategories,
            'force': const {'edgeLength': 5, 'repulsion': 20, 'gravity': 0.2},
            'edges': webkitLinks,
          },
        ],
      },
    );
  }
}
