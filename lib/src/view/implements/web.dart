import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:ui_web';

import 'package:flutter/widgets.dart';
import 'package:graphify/src/controller/implements/web.dart';
import 'package:graphify/src/controller/interface.dart' as controller_interface;
import 'package:graphify/src/resources/dependencies.js.dart';
import 'package:graphify/src/resources/lib/echarts.gl.min.dart' deferred as gl;
import 'package:graphify/src/utils/inject_script.dart';
import 'package:graphify/src/view/_interface.dart' as g_view;
import 'package:graphify/src/view/chart_iframe.dart';
import 'package:web/web.dart';

/// Renders a chart in an iframe.
class GraphifyView extends g_view.GraphifyView {
  const GraphifyView({
    super.key,
    super.controller,
    super.initialOptions,
    super.onConsoleMessage,
    super.onCreated,
    super.theme,
    super.renderer,
    super.echartsGl,
  });

  @override
  State<GraphifyView> createState() => _GraphifyViewState();
}

class _GraphifyViewState extends State<GraphifyView> {
  late final controller_interface.GraphifyController _controller =
      widget.controller ?? GraphifyController();
  // Built once, so parent rebuilds skip the platform view subtree.
  late final _view = HtmlElementView(viewType: _uid);

  // Holds the iframe back until echarts-gl, which must load before its chart.
  late bool _ready = !widget.loadsEchartsGl;

  String get _uid => _controller.uid;

  // Declared by chartScripts, which run in this page.
  JSObject get _handlers => globalContext['graphify_handlers']! as JSObject;

  @override
  void initState() {
    super.initState();
    injectScript('graphify-chart-dependency', dependencies);
    if (!_ready) unawaited(_loadEchartsGl());
    _handlers[_uid] = (JSString message) {
      _controller.onChartClick(message.toDart);
    }.toJS;
    platformViewRegistry.registerViewFactory(
      _uid,
      _iframeFactory(WeakReference(this)),
    );
    widget.onCreated?.call();
  }

  Future<void> _loadEchartsGl() async {
    await gl.loadLibrary();
    injectScript('graphify-chart-gl', gl.echartsGlMin);
    if (mounted) setState(() => _ready = true);
  }

  @override
  Widget build(BuildContext context) =>
      _ready ? _view : const SizedBox.expand();

  // The registry never drops factories: a weak State lets disposed charts be
  // collected. Static, so the closure cannot capture `this`.
  static HTMLIFrameElement Function(int) _iframeFactory(
    WeakReference<_GraphifyViewState> state,
  ) =>
      (_) => state.target?._createIFrame() ?? HTMLIFrameElement();

  HTMLIFrameElement _createIFrame() => chartIFrame(
    id: _uid,
    theme: widget.theme,
    renderer: widget.renderer,
    onLoad: () => _controller.onPageLoaded(
      widget.initialOptions,
      echartsGl: widget.loadsEchartsGl,
    ),
    onError: widget.onConsoleMessage,
  );

  @override
  void dispose() {
    _handlers.delete(_uid.toJS);
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }
}
