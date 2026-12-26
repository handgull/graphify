import 'dart:js_interop';

import 'package:graphify/src/resources/index.html.dart';
import 'package:graphify/src/view/graphify_renderer.dart';
import 'package:web/web.dart';

/// The iframe hosting the chart [id] on the web: it calls [onLoad] once its
/// page has loaded and passes its errors to [onError].
HTMLIFrameElement chartIFrame({
  required String id,
  required Object? theme,
  required GraphifyRenderer renderer,
  required void Function() onLoad,
  void Function(Event)? onError,
}) => HTMLIFrameElement()
  ..id = 'graphify_$id'
  ..style.width = '100%'
  ..style.height = '100%'
  ..style.border = 'none'
  ..srcdoc = indexHtml(id: id, theme: theme, renderer: renderer).toJS
  ..onLoad.listen((_) => onLoad())
  ..onError.listen(onError);
