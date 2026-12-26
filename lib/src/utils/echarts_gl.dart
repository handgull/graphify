const _glComponents = {
  'grid3D',
  'xAxis3D',
  'yAxis3D',
  'zAxis3D',
  'geo3D',
  'globe',
  'mapbox3D',
  'maptalks3D',
};

const _glSeries = {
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
};

/// Whether [options] use a component or series that needs echarts-gl.
bool needsEchartsGl(Map<String, dynamic>? options) {
  if (options == null) return false;
  final series = options['series'];
  // Timeline options nest whole option sets.
  final nested = [
    options['baseOption'],
    if (options['options'] case final List<dynamic> list) ...list,
  ];
  return options.keys.any(_glComponents.contains) ||
      (series is List ? series : [series]).any(
        (s) => s is Map && _glSeries.contains(s['type']),
      ) ||
      nested.any((o) => o is Map<String, dynamic> && needsEchartsGl(o));
}
