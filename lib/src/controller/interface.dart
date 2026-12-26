import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:graphify/src/utils/echarts_gl.dart';
import 'package:graphify/src/utils/uid.dart';

/// Drives one chart: updates it, reports its events and releases it.
abstract class GraphifyController {
  /// Identifies the chart on the JavaScript side.
  final String uid = UID.generate();

  final _loaded = Completer<void>();
  var _echartsGl = false;
  final _events = StreamController<Map<String, dynamic>>.broadcast();

  /// Every click, with the fields echarts reports (`componentType`,
  /// `seriesName`, `dataIndex`, `value`...), plus any JSON object the page
  /// posts itself.
  Stream<Map<String, dynamic>> get chartClickedEvent => _events.stream;

  /// Merges [options] into the chart's; `null` stands for an empty set.
  ///
  /// Updates sent before the chart page has loaded wait for it, in order. The
  /// chart redraws on the next frame, once for all the updates in between.
  /// Throws a [StateError] if [options] use echarts-gl and the chart did not
  /// load it: see `GraphifyView.echartsGl`.
  Future<void> update(Map<String, dynamic>? options) async {
    await _loaded.future;
    if (!_echartsGl && needsEchartsGl(options)) {
      throw StateError(
        'These options use echarts-gl, which this chart did not load: '
        'create its GraphifyView with echartsGl: true.',
      );
    }
    await applyOptions(options);
  }

  /// Releases the chart instance and closes [chartClickedEvent].
  void dispose() {
    unawaited(_loaded.future.then((_) => disposeChart()));
    unawaited(_events.close());
  }

  /// Called by `GraphifyView` each time the chart page loads, with or without
  /// [echartsGl]: applies [initialOptions], then the updates waiting for it.
  void onPageLoaded(
    Map<String, dynamic>? initialOptions, {
    bool echartsGl = false,
  }) {
    _echartsGl = echartsGl;
    // Sent synchronously, so before the updates waiting for `_loaded`.
    unawaited(applyOptions(initialOptions));
    if (!_loaded.isCompleted) _loaded.complete();
  }

  /// Called by `GraphifyView` with each message the chart page posts; all but
  /// JSON objects are dropped.
  void onChartClick(String message) {
    try {
      final event = jsonDecode(message);
      if (event is Map<String, dynamic> && !_events.isClosed) {
        _events.add(event);
      }
    } on FormatException {
      // Not JSON.
    }
  }

  /// Must send [options] synchronously, so calls reach the page in order.
  @protected
  Future<void> applyOptions(Map<String, dynamic>? options);

  @protected
  Future<void> disposeChart();
}
