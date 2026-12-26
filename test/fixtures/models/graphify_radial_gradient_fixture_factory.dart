import 'package:data_fixture_dart/data_fixture_dart.dart';
import 'package:graphify/graphify.dart';

import 'graphify_gradient_color_stop_fixture_factory.dart';

extension GraphifyRadialGradientFixture on GraphifyRadialGradient {
  static GraphifyRadialGradientFixtureFactory factory() =>
      GraphifyRadialGradientFixtureFactory();
}

class GraphifyRadialGradientFixtureFactory
    extends JsonFixtureFactory<GraphifyRadialGradient> {
  @override
  FixtureDefinition<GraphifyRadialGradient> definition() => define(
    (faker) => GraphifyRadialGradient(
      id: faker.integer(min: 1, max: 999),
      x: faker.decimal(),
      y: faker.decimal(),
      r: faker.decimal(),
      colorStops: GraphifyGradientColorStopFixture.factory().makeMany(2),
      // Never the default, so that dropping it shows.
      global: true,
    ),
  );

  @override
  JsonFixtureDefinition<GraphifyRadialGradient> jsonDefinition() => defineJson(
    (object) => {
      'id': object.id,
      'type': 'radial',
      'colorStops': GraphifyGradientColorStopFixture.factory().makeManyJsonFrom(
        object.colorStops,
      ),
      'global': object.global,
      'x': object.x,
      'y': object.y,
      'r': object.r,
    },
  );
}
