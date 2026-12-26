@TestOn('vm')
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:graphify/graphify.dart' show GraphifyRenderer;
import 'package:graphify/src/controller/implements/mobile.dart';
import 'package:graphify/src/resources/dependencies.js.dart';
import 'package:graphify/src/resources/index.html.dart';
import 'package:graphify/src/resources/lib/echarts.gl.min.dart';
import 'package:graphify/src/view/implements/mobile.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../fixtures/payloads/chart_click_event_fixture_factory.dart';
import '../../fixtures/payloads/chart_options_fixture_factory.dart';
import '../../helpers/fake_webview_platform.dart';

void main() {
  const scripts = '<script>$dependencies</script>';
  const glScripts = '$scripts<script>$echartsGlMin</script>';

  late FakeWebViewPlatform platform;
  late Map<String, dynamic> options;

  // No controller here: its futures would escape the tests' fake async zone.
  setUp(() {
    platform = registerFakeWebViewPlatform();
    options = ChartOptionsFixture.factory().make();
  });

  FakeWebViewController webView() => platform.controllers.single;

  Future<void> load(WidgetTester tester, Widget view) async {
    await tester.pumpWidget(view);
    webView().finishPageLoad();
    await tester.pump();
  }

  Future<void> unmount(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
  }

  testWidgets('[GraphifyView] keeps one WebView however often it '
      'rebuilds', (tester) async {
    final view = find.byType(WebViewWidget);
    await tester.pumpWidget(const GraphifyView());
    final first = tester.widget(view);

    await tester.pumpWidget(GraphifyView(initialOptions: options));

    expect(platform.controllers, hasLength(1));
    expect(tester.widget(view), same(first));
  });

  testWidgets('[GraphifyView] sets the WebView up before loading the '
      'page', (tester) async {
    await tester.pumpWidget(const GraphifyView());

    expect(webView().javaScriptMode, JavaScriptMode.unrestricted);
    expect(webView().backgroundColor, const Color(0x00000000));
    expect(webView().calls, [
      'setJavaScriptMode',
      'setBackgroundColor',
      'setOnConsoleMessage',
      'addJavaScriptChannel',
      'setPlatformNavigationDelegate',
      'loadHtmlString',
    ]);
  });

  for (final (name, echartsGl, options, dependencies) in [
    (
      'without echarts-gl for a plain chart',
      false,
      ChartOptionsFixture.factory().make(),
      scripts,
    ),
    (
      'with echarts-gl for 3D initial options',
      false,
      ChartOptionsFixture.factory().gl().make(),
      glScripts,
    ),
    ('with echarts-gl when asked to', true, null, glScripts),
  ]) {
    testWidgets('[GraphifyView] loads the chart page $name', (tester) async {
      final controller = GraphifyController();
      await tester.pumpWidget(
        GraphifyView(
          controller: controller,
          initialOptions: options,
          echartsGl: echartsGl,
        ),
      );

      expect(
        webView().html,
        indexHtml(id: controller.uid, dependencies: dependencies),
      );
    });
  }

  testWidgets('[GraphifyView] draws the chart with the given theme and '
      'renderer', (tester) async {
    final controller = GraphifyController();
    await tester.pumpWidget(
      GraphifyView(
        controller: controller,
        theme: null,
        renderer: GraphifyRenderer.svg,
      ),
    );

    expect(
      webView().html,
      indexHtml(
        id: controller.uid,
        dependencies: scripts,
        theme: null,
        renderer: GraphifyRenderer.svg,
      ),
    );
  });

  testWidgets('[GraphifyView] lets the controller apply 3D options once '
      'echarts-gl is loaded', (tester) async {
    final controller = GraphifyController();
    final options = ChartOptionsFixture.factory().gl().make();
    await load(tester, GraphifyView(controller: controller, echartsGl: true));

    await controller.update(options);

    expect(webView().scripts, [
      controller.updateScript(),
      controller.updateScript(options),
    ]);
  });

  testWidgets('[GraphifyView] applies the initial options, then the early '
      'updates, once the page has loaded', (tester) async {
    final controller = GraphifyController();
    final early = ChartOptionsFixture.factory().make();
    await tester.pumpWidget(
      GraphifyView(controller: controller, initialOptions: options),
    );
    unawaited(controller.update(early));
    await tester.pump();
    expect(webView().scripts, isEmpty);

    webView().finishPageLoad();
    await tester.pump();

    expect(webView().scripts, [
      controller.updateScript(options),
      controller.updateScript(early),
    ]);
  });

  testWidgets('[GraphifyView] streams the events the page posts on its '
      'channel', (tester) async {
    final controller = GraphifyController();
    final event = ChartClickEventFixture.factory().make();
    final events = <Map<String, dynamic>>[];
    controller.chartClickedEvent.listen(events.add);
    await tester.pumpWidget(GraphifyView(controller: controller));

    webView().postMessage('ClickEventChannel', jsonEncode(event));
    await tester.pump();

    expect(events, [event]);
  });

  testWidgets('[GraphifyView] reports the chart created once, before applying '
      'the options', (tester) async {
    final scriptsWhenCreated = <int>[];

    await load(
      tester,
      GraphifyView(
        onCreated: () => scriptsWhenCreated.add(webView().scripts.length),
      ),
    );

    expect(scriptsWhenCreated, [0]);
    expect(webView().scripts, hasLength(1));
  });

  testWidgets('[GraphifyView] uses the latest widget configuration once the '
      'page has loaded', (tester) async {
    final controller = GraphifyController();
    final created = <String>[];
    await tester.pumpWidget(
      GraphifyView(
        controller: controller,
        initialOptions: const {'v': 1},
        onCreated: () => created.add('first'),
      ),
    );

    await load(
      tester,
      GraphifyView(
        controller: controller,
        initialOptions: options,
        onCreated: () => created.add('second'),
      ),
    );

    expect(created, ['second']);
    expect(webView().scripts, [controller.updateScript(options)]);
  });

  group('when the page logs a message', () {
    const message = JavaScriptConsoleMessage(
      level: JavaScriptLogLevel.error,
      message: 'boom',
    );

    testWidgets('[GraphifyView] forwards it to onConsoleMessage', (
      tester,
    ) async {
      final received = <Object>[];
      await tester.pumpWidget(GraphifyView(onConsoleMessage: received.add));

      webView().onConsoleMessage!(message);

      expect(received, [message]);
    });

    testWidgets('[GraphifyView] swallows it without onConsoleMessage', (
      tester,
    ) async {
      await tester.pumpWidget(const GraphifyView());

      expect(() => webView().onConsoleMessage!(message), returnsNormally);
    });
  });

  group('when disposed', () {
    testWidgets('[GraphifyView] disposes the chart it created itself', (
      tester,
    ) async {
      await load(tester, const GraphifyView());

      await unmount(tester);

      expect(webView().scripts.last, startsWith('window.disposeChart("'));
    });

    testWidgets('[GraphifyView] runs nothing for a page that never loaded', (
      tester,
    ) async {
      await tester.pumpWidget(const GraphifyView());

      await unmount(tester);

      expect(webView().scripts, isEmpty);
    });

    testWidgets('[GraphifyView] leaves a given controller to its owner, '
        'clearing the WebView storage and cache', (tester) async {
      final controller = GraphifyController();
      await load(tester, GraphifyView(controller: controller));

      await unmount(tester);

      expect(webView().scripts, [controller.updateScript()]);
      expect(
        webView().calls,
        containsAllInOrder(['clearLocalStorage', 'clearCache']),
      );
    });
  });
}
