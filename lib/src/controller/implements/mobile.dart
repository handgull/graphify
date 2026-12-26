import 'dart:convert';

import 'package:graphify/src/controller/interface.dart' as controller_interface;
import 'package:graphify/src/controller/js_methods.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Drives the chart through the WebView `GraphifyView` hands it.
class GraphifyController extends controller_interface.GraphifyController {
  late final WebViewController _connector;

  /// The WebView hosting the chart; set once, by `GraphifyView`.
  // A setter, so subclasses can override it to grab the WebView.
  // ignore: avoid_setters_without_getters
  set connector(WebViewController connector) => _connector = connector;

  @override
  Future<void> applyOptions(Map<String, dynamic>? options) =>
      _connector.runJavaScript(
        'window.${JsMethods.updateChart}("$uid", ${jsonEncode(options ?? {})})',
      );

  @override
  Future<void> disposeChart() =>
      _connector.runJavaScript('window.${JsMethods.disposeChart}("$uid")');
}
