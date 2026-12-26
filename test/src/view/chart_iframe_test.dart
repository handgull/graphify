@TestOn('browser')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:graphify/src/resources/index.html.dart';
import 'package:graphify/src/view/chart_iframe.dart';
import 'package:graphify/src/view/graphify_renderer.dart';
import 'package:web/web.dart';

void main() {
  group('[chartIFrame]', () {
    HTMLIFrameElement iframe({
      void Function()? onLoad,
      void Function(Event)? onError,
    }) => chartIFrame(
      id: 'abc',
      theme: null,
      renderer: GraphifyRenderer.svg,
      onLoad: onLoad ?? () {},
      onError: onError,
    );

    test('hosts the chart page, filling its view without a border', () {
      final element = iframe();

      expect(element.id, 'graphify_abc');
      expect(element.style.width, '100%');
      expect(element.style.height, '100%');
      expect(element.style.borderStyle, 'none');
      expect(
        element.srcdoc.toString(),
        indexHtml(id: 'abc', theme: null, renderer: GraphifyRenderer.svg),
      );
    });

    test('reports each page load', () async {
      var loads = 0;
      iframe(onLoad: () => loads++)
        ..dispatchEvent(Event('load'))
        ..dispatchEvent(Event('load'));
      await pumpEventQueue();

      expect(loads, 2);
    });

    test('passes its errors on', () async {
      final errors = <Event>[];
      final error = Event('error');

      iframe(onError: errors.add).dispatchEvent(error);
      await pumpEventQueue();

      expect(errors, [error]);
    });

    test('ignores its errors without a handler', () async {
      iframe().dispatchEvent(Event('error'));
      await pumpEventQueue();
    });
  });
}
