import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:graphify/src/controller/implements/mobile.dart';
import 'package:webview_flutter_platform_interface/'
    'webview_flutter_platform_interface.dart';

/// Loads nothing and records every call. Calls it does not override throw, so
/// an unexpected one fails the test.
class FakeWebViewPlatform extends WebViewPlatform {
  final controllers = <FakeWebViewController>[];

  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) {
    final controller = FakeWebViewController(params);
    controllers.add(controller);
    return controller;
  }

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) => _FakeWebViewWidget(params);

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) => FakeNavigationDelegate(params);
}

extension UpdateScript on GraphifyController {
  /// The script that sends [options] to the chart page.
  String updateScript([Map<String, dynamic> options = const {}]) =>
      'window.updateChart("$uid", ${jsonEncode(options)})';
}

FakeWebViewPlatform registerFakeWebViewPlatform() {
  final platform = FakeWebViewPlatform();
  WebViewPlatform.instance = platform;
  return platform;
}

class FakeWebViewController extends PlatformWebViewController {
  FakeWebViewController(super.params) : super.implementation();

  final calls = <String>[];
  final scripts = <String>[];
  final channels = <String, JavaScriptChannelParams>{};
  JavaScriptMode? javaScriptMode;
  Color? backgroundColor;
  void Function(JavaScriptConsoleMessage)? onConsoleMessage;
  String? html;
  FakeNavigationDelegate? navigationDelegate;

  /// Lets a test delay or fail [runJavaScript].
  Future<void> Function(String javaScript)? onRunJavaScript;

  /// Posts [message] on the channel [name], as the page's JavaScript does.
  void postMessage(String name, String message) =>
      channels[name]!.onMessageReceived(JavaScriptMessage(message: message));

  void finishPageLoad() => navigationDelegate!.onPageFinished!('about:blank');

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {
    calls.add('setJavaScriptMode');
    this.javaScriptMode = javaScriptMode;
  }

  @override
  Future<void> setBackgroundColor(Color color) async {
    calls.add('setBackgroundColor');
    backgroundColor = color;
  }

  @override
  Future<void> setOnConsoleMessage(
    void Function(JavaScriptConsoleMessage) onConsoleMessage,
  ) async {
    calls.add('setOnConsoleMessage');
    this.onConsoleMessage = onConsoleMessage;
  }

  @override
  Future<void> addJavaScriptChannel(JavaScriptChannelParams params) async {
    calls.add('addJavaScriptChannel');
    channels[params.name] = params;
  }

  @override
  Future<void> loadHtmlString(String html, {String? baseUrl}) async {
    calls.add('loadHtmlString');
    this.html = html;
  }

  @override
  Future<void> setPlatformNavigationDelegate(
    PlatformNavigationDelegate handler,
  ) async {
    calls.add('setPlatformNavigationDelegate');
    navigationDelegate = handler as FakeNavigationDelegate;
  }

  @override
  Future<void> clearLocalStorage() async => calls.add('clearLocalStorage');

  @override
  Future<void> clearCache() async => calls.add('clearCache');

  @override
  Future<void> runJavaScript(String javaScript) async {
    scripts.add(javaScript);
    await onRunJavaScript?.call(javaScript);
  }
}

class FakeNavigationDelegate extends PlatformNavigationDelegate {
  FakeNavigationDelegate(super.params) : super.implementation();

  PageEventCallback? onPageFinished;

  @override
  Future<void> setOnPageFinished(PageEventCallback onPageFinished) async =>
      this.onPageFinished = onPageFinished;
}

class _FakeWebViewWidget extends PlatformWebViewWidget {
  _FakeWebViewWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
