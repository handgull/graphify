import 'package:flutter_test/flutter_test.dart';
import 'package:graphify/graphify.dart' show GraphifyRenderer;
import 'package:graphify/src/controller/js_methods.dart';
import 'package:graphify/src/resources/dependencies.js.dart';
import 'package:graphify/src/resources/index.html.dart';
import 'package:graphify/src/resources/lib/echarts.gl.min.dart';
import 'package:graphify/src/resources/lib/echarts.min.dart';

void main() {
  // Downstream controllers hook these names directly: keep them stable.
  for (final snippet in [
    'function ${JsMethods.initChart}',
    'function ${JsMethods.updateChart}',
    'function ${JsMethods.disposeChart}',
    'function ${JsMethods.normalizeJson}',
    'const graphify_charts = {};',
    'graphify_charts[chart_id] = { chart, option };',
    'var graphify_handlers = {};',
    "chart.on('click', function (params) {",
    'postChartEvent(chart_id, event);',
    'window.ClickEventChannel.postMessage',
  ]) {
    test('[chartScripts] keeps "$snippet"', () {
      expect(chartScripts, contains(snippet));
    });
  }

  test('[chartScripts] normalizes the options before every setOption', () {
    expect(
      'option = ${JsMethods.normalizeJson}(option);'.allMatches(chartScripts),
      hasLength(2),
    );
  });

  test('[dependencies] chains echarts 6 and chartScripts, leaving echarts-gl '
      'out', () {
    expect(echartsMin, contains('version="6.1.0"'));
    expect(dependencies, '$echartsMin $chartScripts');
    expect(dependencies, isNot(contains(echartsGlMin)));
  });

  test('[dependencies] are ASCII, which Dart stores in one byte per '
      'character', () {
    expect(
      (dependencies + echartsGlMin).codeUnits.every((c) => c < 128),
      isTrue,
    );
  });

  final html = indexHtml(id: 'chart-id');

  for (final (name, snippet) in [
    ('has a #chart element', '<div id="chart"></div>'),
    ('keeps the background transparent', 'background-color: transparent;'),
    (
      'runs echarts from the parent page when it has one',
      'const context = '
          '(window.parent && window.parent.window) || window || {};',
    ),
    (
      'draws a dark canvas chart by default',
      'context.echarts.init(dom, "dark", '
          "{ renderer: 'canvas', useDirtyRect: false });",
    ),
    (
      'registers an empty chart under its id',
      "context.initChart('chart-id', chart, {});",
    ),
    (
      'resizes the chart with the window',
      "window.addEventListener('resize', chart.resize);",
    ),
  ]) {
    test('[indexHtml] $name', () => expect(html, contains(snippet)));
  }

  test('[indexHtml] starts with the doctype', () {
    expect(html, startsWith('<!DOCTYPE html>'));
  });

  for (final (theme, js) in [
    ('default', '"default"'),
    (null, 'null'),
    (
      {
        'color': ['#f00'],
      },
      '{"color":["#f00"]}',
    ),
    ('x", alert(1), "', r'"x\", alert(1), \""'),
  ]) {
    test('[indexHtml] passes the theme $theme as $js', () {
      expect(
        indexHtml(id: 'chart-id', theme: theme),
        contains('echarts.init(dom, $js, { renderer'),
      );
    });
  }

  test('[indexHtml] draws with the requested renderer', () {
    expect(
      indexHtml(id: 'chart-id', renderer: GraphifyRenderer.svg),
      contains("{ renderer: 'svg', useDirtyRect: false }"),
    );
  });

  test('[indexHtml] inlines the dependencies before the chart script', () {
    const deps = '<script>deps</script>';

    expect(
      indexHtml(id: 'chart-id', dependencies: deps),
      stringContainsInOrder([deps, 'context.initChart']),
    );
    expect(html, indexHtml(id: 'chart-id', dependencies: ''));
  });
}
