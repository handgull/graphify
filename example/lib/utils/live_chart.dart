import 'dart:async';

import 'package:graphify/graphify.dart';
import 'package:material_ui/material_ui.dart';

/// A chart whose controller pushes [nextSeries] every two seconds.
class LiveChart extends StatefulWidget {
  const LiveChart({
    required this.initialOptions,
    required this.nextSeries,
    this.onConsoleMessage,
    this.onCreated,
    super.key,
  });

  final Map<String, dynamic> initialOptions;
  final List<Map<String, dynamic>> Function() nextSeries;
  final void Function(Object message)? onConsoleMessage;
  final VoidCallback? onCreated;

  @override
  State<LiveChart> createState() => _LiveChartState();
}

class _LiveChartState extends State<LiveChart> {
  final _controller = GraphifyController();
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: 2),
      (_) => unawaited(_controller.update({'series': widget.nextSeries()})),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GraphifyView(
      controller: _controller,
      initialOptions: widget.initialOptions,
      onConsoleMessage: widget.onConsoleMessage,
      onCreated: widget.onCreated,
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    _controller.dispose();
    super.dispose();
  }
}
