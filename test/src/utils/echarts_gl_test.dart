import 'package:flutter_test/flutter_test.dart';
import 'package:graphify/src/utils/echarts_gl.dart';

import '../../fixtures/payloads/chart_options_fixture_factory.dart';

void main() {
  final plain = ChartOptionsFixture.factory().make();
  final gl = ChartOptionsFixture.factory().gl().make();

  for (final (name, options) in <(String, Map<String, dynamic>?)>[
    ('no options', null),
    ('empty options', {}),
    ('plain echarts options', plain),
    (
      'series entries that are not maps',
      {
        'series': ['bar3D', 3, null],
      },
    ),
  ]) {
    test('[needsEchartsGl] is false for $name', () {
      expect(needsEchartsGl(options), isFalse);
    });
  }

  for (final (name, options) in <(String, Map<String, dynamic>)>[
    for (final component in [
      'grid3D',
      'xAxis3D',
      'yAxis3D',
      'zAxis3D',
      'geo3D',
      'globe',
      'mapbox3D',
      'maptalks3D',
    ])
      ('the $component component', {component: <String, dynamic>{}}),
    for (final type in [
      'bar3D',
      'line3D',
      'scatter3D',
      'lines3D',
      'map3D',
      'surface',
      'polygons3D',
      'scatterGL',
      'graphGL',
      'flowGL',
      'linesGL',
    ])
      (
        'a $type series',
        {
          'series': [
            {'type': 'line'},
            {'type': type},
          ],
        },
      ),
    (
      'a single series given as a map',
      {
        'series': {'type': 'scatterGL'},
      },
    ),
    ('timeline base options', {'baseOption': gl}),
    (
      'a timeline option set',
      {
        'options': [plain, gl],
      },
    ),
  ]) {
    test('[needsEchartsGl] is true for $name', () {
      expect(needsEchartsGl(options), isTrue);
    });
  }
}
