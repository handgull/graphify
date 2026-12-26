import 'package:flutter_test/flutter_test.dart';
import 'package:graphify/src/controller/implements/facade.dart';

void main() {
  final controller = GraphifyController();

  for (final (name, call) in <(String, void Function())>[
    ('update', () => controller.update(null)),
    ('dispose', controller.dispose),
    ('applyOptions', () => controller.applyOptions(null)),
    ('disposeChart', controller.disposeChart),
  ]) {
    test('[GraphifyController] throws on $name on an unsupported platform', () {
      expect(call, throwsUnimplementedError);
    });
  }
}
