import 'dart:math';

import 'package:graphify/graphify.dart';
import 'package:graphify_example/utils/helpers.dart';
import 'package:material_ui/material_ui.dart';

class HeatmapDiscreteMappingOfColor extends StatelessWidget {
  const HeatmapDiscreteMappingOfColor({super.key});

  @override
  Widget build(BuildContext context) {
    final noise = _PerlinNoise(Random().nextInt(65536));

    return GraphifyView(
      initialOptions: {
        'tooltip': const <String, dynamic>{},
        'grid': const {'right': 140, 'left': 40},
        'xAxis': {'type': 'category', 'data': List.generate(201, (i) => i)},
        'yAxis': {'type': 'category', 'data': List.generate(100, (i) => i)},
        'visualMap': const {
          'type': 'piecewise',
          'min': 0,
          'max': 1,
          'left': 'right',
          'top': 'center',
          'calculable': true,
          'realtime': false,
          'splitNumber': 8,
          'inRange': {'color': blueToRed},
        },
        'series': [
          {
            'name': 'Gaussian',
            'type': 'heatmap',
            'data': [
              for (var x = 0; x <= 200; x++)
                for (var y = 0; y <= 100; y++)
                  [x, y, noise.at(x / 40, y / 20) + 0.5],
            ],
            'emphasis': const {
              'itemStyle': {'borderColor': '#333', 'borderWidth': 1},
            },
            'progressive': 1000,
            'animation': false,
          },
        ],
      },
    );
  }
}

final List<int> _permutation = decodeList('''
[151,160,137,91,90,15,131,13,201,95,96,53,194,233,7,225,140,36,103,30,69,142,8,
99,37,240,21,10,23,190,6,148,247,120,234,75,0,26,197,62,94,252,219,203,117,35,
11,32,57,177,33,88,237,149,56,87,174,20,125,136,171,168,68,175,74,165,71,134,
139,48,27,166,77,146,158,231,83,111,229,122,60,211,133,230,220,105,92,41,55,46,
245,40,244,102,143,54,65,25,63,161,1,216,80,73,209,76,132,187,208,89,18,169,
200,196,135,130,116,188,159,86,164,100,109,198,173,186,3,64,52,217,226,250,124,
123,5,202,38,147,118,126,255,82,85,212,207,206,59,227,47,16,58,17,182,189,28,
42,223,183,170,213,119,248,152,2,44,154,163,70,221,153,101,155,167,43,172,9,
129,22,39,253,19,98,108,110,79,113,224,232,178,185,112,104,218,246,97,228,251,
34,242,193,238,210,144,12,191,179,162,241,81,51,145,235,249,14,239,107,49,192,
214,31,181,199,106,157,184,84,204,176,115,121,50,45,127,4,150,254,138,236,205,
93,222,114,67,29,24,72,243,141,128,195,78,66,215,61,156,180]
''');

class _PerlinNoise {
  /// Mixes the two bytes of [seed] into the permutation.
  _PerlinNoise(int seed)
    : _hashes = [
        for (final (i, value) in _permutation.indexed)
          value ^ (i.isOdd ? seed & 255 : seed >> 8),
      ];

  static const _gradients = [
    (1, 1),
    (-1, 1),
    (1, -1),
    (-1, -1),
    (1, 0),
    (-1, 0),
    (1, 0),
    (-1, 0),
    (0, 1),
    (0, -1),
    (0, 1),
    (0, -1),
  ];

  final List<int> _hashes;

  double at(double x, double y) {
    final (left, top) = (x.floor(), y.floor());
    final (dx, dy) = (x - left, y - top);
    final u = _fade(dx);
    return _lerp(
      _lerp(_corner(left, top, dx, dy), _corner(left + 1, top, dx - 1, dy), u),
      _lerp(
        _corner(left, top + 1, dx, dy - 1),
        _corner(left + 1, top + 1, dx - 1, dy - 1),
        u,
      ),
      _fade(dy),
    );
  }

  double _corner(int x, int y, double dx, double dy) {
    final hash = _hashes[(x + _hashes[y & 255]) & 255];
    final (gradientX, gradientY) = _gradients[hash % 12];
    return gradientX * dx + gradientY * dy;
  }

  double _fade(double t) => t * t * t * (t * (t * 6 - 15) + 10);

  double _lerp(double a, double b, double t) => (1 - t) * a + t * b;
}
