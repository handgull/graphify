import 'package:data_fixture_dart/data_fixture_dart.dart';
import 'package:graphify/graphify.dart';

import 'graphify_gradient_color_stop_fixture_factory.dart';

extension GraphifyLinearGradientFixture on GraphifyLinearGradient {
  static GraphifyLinearGradientFixtureFactory factory() =>
      GraphifyLinearGradientFixtureFactory();
}

class GraphifyLinearGradientFixtureFactory
    extends JsonFixtureFactory<GraphifyLinearGradient> {
  @override
  FixtureDefinition<GraphifyLinearGradient> definition() => define(
    (faker) => GraphifyLinearGradient(
      id: faker.integer(min: 1, max: 999),
      x: faker.decimal(),
      y: faker.decimal(),
      x2: faker.decimal(),
      y2: faker.decimal(),
      colorStops: GraphifyGradientColorStopFixture.factory().makeMany(2),
      // Never the default, so that dropping it shows.
      global: true,
    ),
  );

  @override
  JsonFixtureDefinition<GraphifyLinearGradient> jsonDefinition() => defineJson(
    (object) => {
      'id': object.id,
      'type': 'linear',
      'colorStops': GraphifyGradientColorStopFixture.factory().makeManyJsonFrom(
        object.colorStops,
      ),
      'global': object.global,
      'x': object.x,
      'y': object.y,
      'x2': object.x2,
      'y2': object.y2,
    },
  );
}
