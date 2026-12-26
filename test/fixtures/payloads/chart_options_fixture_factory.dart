import 'package:data_fixture_dart/data_fixture_dart.dart';

extension ChartOptionsFixture on Map<String, dynamic> {
  static ChartOptionsFixtureFactory factory() => ChartOptionsFixtureFactory();
}

class ChartOptionsFixtureFactory extends FixtureFactory<Map<String, dynamic>> {
  @override
  FixtureDefinition<Map<String, dynamic>> definition() => define(
    (faker) => {
      'title': {'text': faker.lorem.word()},
      'xAxis': {'type': 'category'},
      'series': [
        {
          'type': faker.pick(['bar', 'line', 'scatter']),
          'data': [for (var i = 0; i < 3; i++) faker.integer(min: 0, max: 999)],
        },
      ],
    },
  );

  /// Options that only work once echarts-gl is loaded.
  FixtureFactory<Map<String, dynamic>> gl() => redefine(
    (options) => {
      ...options,
      'series': [
        {'type': 'bar3D'},
      ],
    },
  );
}
