@TestOn('browser')
library;

import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter_test/flutter_test.dart';
import 'package:graphify/src/controller/implements/web.dart';

import '../../fixtures/payloads/chart_options_fixture_factory.dart';

void main() {
  late List<List<String>> calls;
  late GraphifyController controller;

  setUp(() {
    calls = [];
    globalContext['updateChart'] = (JSString id, JSString options) {
      calls.add(['updateChart', id.toDart, options.toDart]);
    }.toJS;
    globalContext['disposeChart'] = (JSString id) {
      calls.add(['disposeChart', id.toDart]);
    }.toJS;
    controller = GraphifyController();
  });

  test('[GraphifyController] waits for the page, then calls window.updateChart '
      'in order', () async {
    final options = ChartOptionsFixture.factory().make();
    final update = controller.update(options);
    await pumpEventQueue();
    expect(calls, isEmpty);

    controller.onPageLoaded(null);
    await update;

    expect(calls, [
      ['updateChart', controller.uid, '{}'],
      ['updateChart', controller.uid, jsonEncode(options)],
    ]);
  });

  test('[GraphifyController] calls window.disposeChart only once the page has '
      'loaded', () async {
    controller.dispose();
    await pumpEventQueue();
    expect(calls, isEmpty);

    controller.onPageLoaded(null);
    await pumpEventQueue();

    expect(calls.last, ['disposeChart', controller.uid]);
  });
}
