import 'package:data_fixture_dart/data_fixture_dart.dart';

extension ChartClickEventFixture on Map<String, dynamic> {
  static ChartClickEventFixtureFactory factory() =>
      ChartClickEventFixtureFactory();
}

class ChartClickEventFixtureFactory
    extends FixtureFactory<Map<String, dynamic>> {
  @override
  FixtureDefinition<Map<String, dynamic>> definition() => define(
    (faker) => {
      'componentType': 'series',
      'seriesName': faker.lorem.word(),
      'dataIndex': faker.integer(min: 0, max: 99),
      'value': [faker.integer(min: 0, max: 99), faker.integer(min: 0, max: 99)],
    },
  );
}
