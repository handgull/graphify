import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:graphify/graphify.dart';

import '../../../fixtures/models/graphify_linear_gradient_fixture_factory.dart';
import '../../../fixtures/models/graphify_radial_gradient_fixture_factory.dart';

void main() {
  test('[GraphifyGradientColorStop] serializes its color as CSS rgba', () {
    const stop = GraphifyGradientColorStop(
      offset: 0.25,
      color: Color(0xFFFF0000),
    );

    expect(stop.toJson(), {'offset': 0.25, 'color': 'rgba(255, 0, 0, ${1.0})'});
  });

  test('[GraphifyLinearGradient] runs left to right with no stops by '
      'default', () {
    expect(const GraphifyLinearGradient().toJson(), {
      'type': 'linear',
      'colorStops': <Object>[],
      'global': false,
      'x': 0,
      'y': 0,
      'x2': 1,
      'y2': 0,
    });
  });

  test('[GraphifyLinearGradient] serializes every field it is given', () {
    final (gradient, json) = GraphifyLinearGradientFixture.factory()
        .makeWithJson();

    expect(gradient.toJson(), json);
  });

  test('[GraphifyRadialGradient] is centered with a half radius and no stops '
      'by default', () {
    expect(const GraphifyRadialGradient().toJson(), {
      'type': 'radial',
      'colorStops': <Object>[],
      'global': false,
      'x': 0.5,
      'y': 0.5,
      'r': 0.5,
    });
  });

  test('[GraphifyRadialGradient] serializes every field it is given', () {
    final (gradient, json) = GraphifyRadialGradientFixture.factory()
        .makeWithJson();

    expect(gradient.toJson(), json);
  });
}
