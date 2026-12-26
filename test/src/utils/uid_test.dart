import 'package:flutter_test/flutter_test.dart';
import 'package:graphify/src/utils/uid.dart';

void main() {
  test('[UID] is 10 characters long, or as long as requested', () {
    expect(UID.generate(), hasLength(10));
    for (final length in [0, 1, 64]) {
      expect(UID.generate(length), hasLength(length));
    }
  });

  test('[UID] only uses characters safe inside a quoted JS string', () {
    expect(UID.generate(1000), matches(RegExp(r'^[a-zA-Z0-9]+$')));
  });

  test('[UID] does not repeat itself', () {
    expect({for (var i = 0; i < 1000; i++) UID.generate()}, hasLength(1000));
  });
}
