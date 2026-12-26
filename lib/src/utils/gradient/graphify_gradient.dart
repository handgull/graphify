import 'dart:ui';

import 'package:graphify/src/utils/color_extension.dart';

/// An echarts gradient fill: put its [toJson] where a color goes.
abstract class GraphifyGradient {
  const GraphifyGradient({
    this.colorStops = const [],
    this.global = false,
    this.id,
  });

  String get type;

  final num? id;
  final List<GraphifyGradientColorStop> colorStops;

  /// Whether the coordinates are in pixels rather than 0-1 fractions.
  final bool global;

  Map<String, dynamic> toJson() => {
    'id': ?id,
    'type': type,
    'colorStops': colorStops.map((e) => e.toJson()).toList(),
    'global': global,
  };
}

class GraphifyGradientColorStop {
  const GraphifyGradientColorStop({required this.offset, required this.color});

  /// Position along the gradient, from 0 to 1.
  final num offset;
  final Color color;

  Map<String, dynamic> toJson() => {'offset': offset, 'color': color.toRGBA};
}
