@TestOn('browser')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:graphify/graphify.dart';
import 'package:graphify/src/controller/implements/web.dart' as web;
import 'package:graphify/src/view/implements/web.dart' as web;

void main() {
  test('[graphify] exports the iframe controller and view on the web', () {
    expect(GraphifyController(), isA<web.GraphifyController>());
    expect(const GraphifyView(), isA<web.GraphifyView>());
  });
}
