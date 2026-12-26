@TestOn('vm')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:graphify/graphify.dart';
import 'package:graphify/src/controller/implements/mobile.dart' as mobile;
import 'package:graphify/src/view/implements/mobile.dart' as mobile;

void main() {
  test('[graphify] exports the WebView controller and view on dart:io', () {
    expect(GraphifyController(), isA<mobile.GraphifyController>());
    expect(const GraphifyView(), isA<mobile.GraphifyView>());
  });

  test('[graphify] exports the renderers', () {
    expect(GraphifyRenderer.values, [
      GraphifyRenderer.canvas,
      GraphifyRenderer.svg,
    ]);
  });
}
