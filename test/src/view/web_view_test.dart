@TestOn('browser')
library;

import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphify/src/controller/implements/web.dart';
import 'package:graphify/src/resources/dependencies.js.dart';
import 'package:graphify/src/resources/lib/echarts.gl.min.dart';
import 'package:graphify/src/view/implements/web.dart';
import 'package:web/web.dart';

import '../../fixtures/payloads/chart_click_event_fixture_factory.dart';
import '../../fixtures/payloads/chart_options_fixture_factory.dart';

void main() {
  final options = ChartOptionsFixture.factory().make();
  final glOptions = ChartOptionsFixture.factory().gl().make();

  Future<void> pumpViews(WidgetTester tester, List<GraphifyView> views) =>
      tester.pumpWidget(
        Row(
          textDirection: TextDirection.ltr,
          children: [for (final view in views) Expanded(child: view)],
        ),
      );

  void expectScript(String id, String source) {
    final scripts = document.querySelectorAll('#$id');
    final script = scripts.item(0)! as HTMLScriptElement;

    expect(scripts.length, 1);
    expect(script.text, source);
    expect(script.parentElement, document.body);
  }

  testWidgets('[GraphifyView] loads the chart scripts into the page once, and '
      'echarts-gl only for the charts using it', (tester) async {
    await pumpViews(tester, [
      const GraphifyView(),
      GraphifyView(initialOptions: options),
    ]);
    expectScript('graphify-chart-dependency', dependencies);
    expect(document.getElementById('graphify-chart-gl'), isNull);

    await tester.pumpWidget(const SizedBox());
    await pumpViews(tester, [
      const GraphifyView(echartsGl: true),
      GraphifyView(initialOptions: glOptions),
    ]);
    expect(find.byType(HtmlElementView), findsNothing);

    await tester.pump(Duration.zero);
    await tester.pump();
    expectScript('graphify-chart-gl', echartsGlMin);
    expect(find.byType(HtmlElementView), findsNWidgets(2));
  });

  testWidgets('[GraphifyView] renders the platform view registered under its '
      'uid', (tester) async {
    final controller = GraphifyController();

    await tester.pumpWidget(GraphifyView(controller: controller));

    expect(
      tester.widget<HtmlElementView>(find.byType(HtmlElementView)).viewType,
      controller.uid,
    );
  });

  testWidgets('[GraphifyView] reports the chart created once, on first '
      'build', (tester) async {
    var created = 0;

    await tester.pumpWidget(GraphifyView(onCreated: () => created++));
    await tester.pumpWidget(GraphifyView(onCreated: () => created++));

    expect(created, 1);
  });

  testWidgets('[GraphifyView] stops routing events when disposed, leaving a '
      'given controller to its owner', (tester) async {
    final event = ChartClickEventFixture.factory().make();
    final events = <Map<String, dynamic>>[];
    final controller = GraphifyController();
    controller.chartClickedEvent.listen(events.add);
    JSAny? handler() =>
        (globalContext['graphify_handlers']! as JSObject)[controller.uid];
    await tester.pumpWidget(GraphifyView(controller: controller));
    expect(handler(), isNotNull);

    await tester.pumpWidget(const SizedBox());
    controller.onChartClick(jsonEncode(event));
    await tester.pump();

    expect(handler(), isNull);
    expect(events, [event]);
  });

  group('once the chart scripts are in the page', () {
    late _FakeChart chart;

    setUp(() => chart = _FakeChart());

    void call(String method, String id, [List<JSAny?> args = const []]) =>
        globalContext.callMethodVarArgs(method.toJS, [id.toJS, ...args]);

    testWidgets('[chartScripts] applies JSON options', (tester) async {
      await tester.pumpWidget(const GraphifyView());

      call('initChart', 'json', [chart.js, '{"a":1}'.toJS]);
      call('updateChart', 'json', [jsonEncode(options).toJS]);

      expect(chart.options.map((option) => option.dartify()), [
        {'a': 1},
        options,
      ]);
    });

    testWidgets('[chartScripts] applies object options as they are', (
      tester,
    ) async {
      final [initial, update] = [JSObject(), JSObject()];
      await tester.pumpWidget(const GraphifyView());

      call('initChart', 'object', [chart.js, initial]);
      call('updateChart', 'object', [update]);

      expect(chart.options, [same(initial), same(update)]);
    });

    testWidgets('[chartScripts] draws a burst of updates once, on the next '
        'frame', (tester) async {
      await tester.pumpWidget(const GraphifyView());
      final chart = (globalContext['echarts']! as JSObject)
          .callMethod<JSObject>(
            'init'.toJS,
            HTMLDivElement(),
            null,
            {'width': 100, 'height': 100}.jsify(),
          );
      call('initChart', 'burst', [chart, JSObject()]);
      var renders = 0;
      chart.callMethod(
        'on'.toJS,
        'rendered'.toJS,
        (JSAny? _) {
          renders++;
        }.toJS,
      );

      for (var i = 0; i < 5; i++) {
        call('updateChart', 'burst', ['{"title":{"text":"$i"}}'.toJS]);
      }
      expect(renders, 0);

      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 200)),
      );
      expect(renders, inInclusiveRange(1, 2));
      call('disposeChart', 'burst');
    });

    testWidgets('[chartScripts] disposes a chart once and forgets it', (
      tester,
    ) async {
      await tester.pumpWidget(const GraphifyView());
      call('initChart', 'dispose', [chart.js, JSObject()]);

      call('disposeChart', 'dispose');
      call('disposeChart', 'dispose');
      call('updateChart', 'dispose', ['{}'.toJS]);

      expect(chart.disposals, 1);
      expect(chart.options, hasLength(1));
    });

    testWidgets('[chartScripts] routes clicks to the controller of the clicked '
        'chart', (tester) async {
      final click = ChartClickEventFixture.factory().make();
      final events = <(String, Map<String, dynamic>)>[];
      final [first, second] = [GraphifyController(), GraphifyController()];
      for (final controller in [first, second]) {
        controller.chartClickedEvent.listen(
          (event) => events.add((controller.uid, event)),
        );
      }
      await pumpViews(tester, [
        GraphifyView(controller: first),
        GraphifyView(controller: second),
      ]);
      call('initChart', first.uid, [_FakeChart().js, JSObject()]);
      call('initChart', second.uid, [chart.js, null]);

      chart.listeners['click']!.callAsFunction(
        null,
        {...click, 'event': 'not forwarded'}.jsify(),
      );
      await tester.pump();

      expect(events.single.$1, second.uid);
      expect(events.single.$2, click);
    });
  });
}

/// The part of an echarts instance that `chartScripts` uses.
class _FakeChart {
  final options = <JSAny?>[];
  final listeners = <String, JSFunction>{};
  int disposals = 0;

  late final JSObject js = JSObject()
    ..['setOption'] = options.add.toJS
    ..['dispose'] = () {
      disposals++;
    }.toJS
    ..['on'] = (JSString event, JSFunction listener) {
      listeners[event.toDart] = listener;
    }.toJS;
}
