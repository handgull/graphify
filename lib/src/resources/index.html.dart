import 'dart:convert';

import 'package:graphify/src/controller/js_methods.dart';
import 'package:graphify/src/view/graphify_renderer.dart';

/// The page hosting the chart [id]; without [dependencies] it uses the scripts
/// of its parent page.
String indexHtml({
  required String id,
  String? dependencies,
  Object? theme = 'dark',
  GraphifyRenderer renderer = GraphifyRenderer.canvas,
}) =>
    '''
<!DOCTYPE html>
    <html>
    <head>
      <meta charset="UTF-8">
      <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=0">
      <style>
        html, body {
          background-color: transparent;
          margin: 0;
          overflow: hidden;
          width: 100%;
          height: 100%;
        }
        #chart { height: -webkit-fill-available; }
      </style>
    </head>
    <body>
      <div id="chart"></div>
      ${dependencies ?? ''}
      <script>
          const dom = document.getElementById('chart');
          const context = (window.parent && window.parent.window) || window || {};
          const chart = context.echarts.init(dom, ${jsonEncode(theme)}, { renderer: '${renderer.name}', useDirtyRect: false });
          context.${JsMethods.initChart}('$id', chart, {});
          window.addEventListener('resize', chart.resize);
      </script>
    </body>
    </html>
''';
