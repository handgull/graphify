import 'package:flutter/widgets.dart';
import 'package:graphify/src/controller/interface.dart';
import 'package:graphify/src/utils/echarts_gl.dart';
import 'package:graphify/src/view/graphify_renderer.dart';

typedef OnConsoleMessage = void Function(Object message);

/// The constructor contract every platform's `GraphifyView` shares.
abstract class GraphifyView extends StatefulWidget {
  const GraphifyView({
    super.key,
    this.controller,
    this.initialOptions,
    this.onConsoleMessage,
    this.onCreated,
    this.theme = 'dark',
    this.renderer = GraphifyRenderer.canvas,
    this.echartsGl = false,
  });

  /// Drives the chart; when `null` the view creates and disposes its own.
  final GraphifyController? controller;

  /// Applied each time the chart page loads.
  final Map<String, dynamic>? initialOptions;

  /// Receives the chart page's console messages (mobile) or errors (web).
  final OnConsoleMessage? onConsoleMessage;

  /// Called once the chart is ready to be driven by [controller].
  final VoidCallback? onCreated;

  /// A registered echarts theme name (`'dark'`, `'default'`), a theme object,
  /// or `null` for the default theme.
  final Object? theme;

  final GraphifyRenderer renderer;

  /// Loads echarts-gl, for 3D and GL components and series.
  ///
  /// Only needed when they first come through `GraphifyController.update`:
  /// [initialOptions] using them load it on their own.
  final bool echartsGl;

  bool get loadsEchartsGl => echartsGl || needsEchartsGl(initialOptions);
}
