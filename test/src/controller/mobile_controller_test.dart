@TestOn('vm')
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:graphify/src/controller/implements/mobile.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../fixtures/payloads/chart_click_event_fixture_factory.dart';
import '../../fixtures/payloads/chart_options_fixture_factory.dart';
import '../../helpers/fake_webview_platform.dart';

void main() {
  late FakeWebViewController webView;
  late GraphifyController controller;
  late Map<String, dynamic> options;

  setUp(() {
    final platform = registerFakeWebViewPlatform();
    controller = GraphifyController()..connector = WebViewController();
    webView = platform.controllers.single;
    options = ChartOptionsFixture.factory().make();
  });

  test('[GraphifyController] holds the updates until the page loads, then runs '
      'them in order after the initial options', () async {
    final [initial, first, second] = ChartOptionsFixture.factory().makeMany(3);
    final updates = [controller.update(first), controller.update(second)];
    await pumpEventQueue();
    expect(webView.scripts, isEmpty);

    controller.onPageLoaded(initial);
    await Future.wait(updates);

    expect(
      webView.scripts,
      [initial, first, second].map(controller.updateScript),
    );
  });

  test('[GraphifyController] reapplies the initial options on every load', () {
    controller
      ..onPageLoaded(options)
      ..onPageLoaded(options);

    expect(webView.scripts, [
      controller.updateScript(options),
      controller.updateScript(options),
    ]);
  });

  test('[GraphifyController] refuses echarts-gl options the page cannot '
      'draw', () async {
    controller.onPageLoaded(null);

    await expectLater(
      controller.update(ChartOptionsFixture.factory().gl().make()),
      throwsA(
        isStateError.having(
          (e) => e.message,
          'message',
          contains('echartsGl: true'),
        ),
      ),
    );
    expect(webView.scripts, [controller.updateScript()]);
  });

  test('[GraphifyController] applies echarts-gl options once it is '
      'loaded', () async {
    final options = ChartOptionsFixture.factory().gl().make();
    controller.onPageLoaded(null, echartsGl: true);

    await controller.update(options);

    expect(webView.scripts.last, controller.updateScript(options));
  });

  group('once the page has loaded', () {
    setUp(() => controller.onPageLoaded(null));

    test('[GraphifyController] calls updateChart with the quoted uid and the '
        'JSON options', () async {
      await controller.update({
        'title': {'text': 'a "quoted" title'},
      });

      expect(
        webView.scripts.last,
        'window.updateChart("${controller.uid}", '
        r'{"title":{"text":"a \"quoted\" title"}})',
      );
    });

    test('[GraphifyController] sends empty options for null', () async {
      await controller.update(null);

      expect(webView.scripts, [
        controller.updateScript(),
        controller.updateScript(),
      ]);
    });

    test('[GraphifyController] completes an update once its script has '
        'run', () async {
      var ran = false;
      webView.onRunJavaScript = (_) async {
        await Future<void>.delayed(Duration.zero);
        ran = true;
      };

      await controller.update(options);

      expect(ran, isTrue);
    });

    test('[GraphifyController] fails an update with the WebView error, then '
        'keeps going', () async {
      webView.onRunJavaScript = (_) async => throw StateError('boom');
      await expectLater(controller.update(null), throwsStateError);

      webView.onRunJavaScript = null;
      await controller.update(options);

      expect(webView.scripts.last, controller.updateScript(options));
    });

    test('[GraphifyController] reports the errors of updates nobody '
        'awaits', () async {
      webView.onRunJavaScript = (_) async => throw StateError('boom');
      final errors = <Object>[];

      await runZonedGuarded(() async {
        unawaited(controller.update(options));
        await pumpEventQueue();
      }, (error, _) => errors.add(error));

      expect(errors, [isStateError]);
    });
  });

  test('[GraphifyController] streams the JSON objects the page posts and drops '
      'the rest', () async {
    final click = ChartClickEventFixture.factory().make();
    final events = expectLater(
      controller.chartClickedEvent,
      emitsInOrder([
        click,
        {'chartZoomed': true},
      ]),
    );

    [
      'not json',
      '[1, 2]',
      '"text"',
      jsonEncode(click),
      '{"chartZoomed":true}',
    ].forEach(controller.onChartClick);

    await events;
  });

  test('[GraphifyController] closes its events on dispose and ignores late '
      'messages', () async {
    final done = expectLater(controller.chartClickedEvent, emitsDone);

    controller
      ..dispose()
      ..onChartClick('{"late":true}');

    await done;
  });

  test('[GraphifyController] calls disposeChart with the quoted uid, after '
      'pending updates', () async {
    unawaited(controller.update(options));
    controller
      ..dispose()
      ..onPageLoaded(null);
    await pumpEventQueue();

    expect(webView.scripts, [
      controller.updateScript(),
      controller.updateScript(options),
      'window.disposeChart("${controller.uid}")',
    ]);
  });

  test('[GraphifyController] can only be attached to one WebView', () {
    expect(
      () => controller.connector = WebViewController(),
      throwsA(isA<Error>()),
    );
  });
}
