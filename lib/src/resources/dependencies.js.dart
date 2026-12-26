import 'package:graphify/src/controller/js_methods.dart';
import 'package:graphify/src/resources/lib/echarts.min.dart';

/// What every chart page needs; echarts-gl comes on top, only where used.
const dependencies = '$echartsMin $chartScripts';

/// The chart registry and the [JsMethods] functions acting on it.
const chartScripts =
    """
    const graphify_charts = {};

    // Web only: charts share the host page there, so events go by chart id.
    var graphify_handlers = {};

    const graphify_click_keys = [
      'componentType', 'componentSubType', 'componentIndex',
      'seriesType', 'seriesIndex', 'seriesId', 'seriesName',
      'name', 'dataIndex', 'dataType', 'data', 'value', 'color',
    ];

    function ${JsMethods.initChart}(chart_id, chart, option) {
      option = ${JsMethods.normalizeJson}(option);
      chart.setOption(option);
      graphify_charts[chart_id] = { chart, option };
      chart.on('click', function (params) {
        const event = {};
        for (const key of graphify_click_keys) event[key] = params[key];
        postChartEvent(chart_id, event);
      });
    }

    function postChartEvent(chart_id, event) {
      const message = JSON.stringify(event);
      if (window.${JsMethods.eventChannel}) {
        window.${JsMethods.eventChannel}.postMessage(message);
      } else if (graphify_handlers[chart_id]) {
        graphify_handlers[chart_id](message);
      }
    }

    function ${JsMethods.updateChart}(chart_id, option) {
      const entry = graphify_charts[chart_id];
      if (!entry) return;
      option = ${JsMethods.normalizeJson}(option);
      // Drawn on the next frame, so a burst of updates is drawn once.
      entry.chart.setOption(option, { lazyUpdate: true });
      entry.option = option;
    }

    function ${JsMethods.disposeChart}(chart_id) {
      graphify_charts[chart_id]?.chart.dispose();
      delete graphify_charts[chart_id];
    }

    function ${JsMethods.normalizeJson}(option) {
      return typeof option === 'object' ? option : JSON.parse(option ?? '{}');
    }
""";
