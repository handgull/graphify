import 'dart:ui';

import 'package:data_fixture_dart/data_fixture_dart.dart';
import 'package:graphify/graphify.dart';
import 'package:graphify/src/utils/color_extension.dart';

extension GraphifyGradientColorStopFixture on GraphifyGradientColorStop {
  static GraphifyGradientColorStopFixtureFactory factory() =>
      GraphifyGradientColorStopFixtureFactory();
}

class GraphifyGradientColorStopFixtureFactory
    extends JsonFixtureFactory<GraphifyGradientColorStop> {
  @override
  FixtureDefinition<GraphifyGradientColorStop> definition() => define(
    (faker) => GraphifyGradientColorStop(
      offset: faker.decimal(),
      color: Color(faker.integer(min: 0, max: 0xFFFFFFFF)),
    ),
  );

  @override
  JsonFixtureDefinition<GraphifyGradientColorStop> jsonDefinition() =>
      defineJson(
        (object) => {'offset': object.offset, 'color': object.color.toRGBA},
      );
}
