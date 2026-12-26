/// Names shared by the Dart side and `chartScripts`.
abstract final class JsMethods {
  static const initChart = 'initChart';
  static const updateChart = 'updateChart';
  static const disposeChart = 'disposeChart';
  static const normalizeJson = 'normalizeJson';

  /// The mobile WebView channel chart events are posted on.
  static const eventChannel = 'ClickEventChannel';
}
