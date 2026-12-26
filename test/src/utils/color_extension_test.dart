import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:graphify/src/utils/color_extension.dart';

void main() {
  // Alphas are interpolated: the VM prints `1.0` where the web prints `1`.
  for (final (name, color, css) in [
    ('0-255 channels', const Color(0xFF102030), 'rgba(16, 32, 48, ${1.0})'),
    (
      'mid-range channels',
      const Color(0xFF808080),
      'rgba(128, 128, 128, ${1.0})',
    ),
    ('white', const Color(0xFFFFFFFF), 'rgba(255, 255, 255, ${1.0})'),
    ('transparent', const Color(0x00000000), 'rgba(0, 0, 0, ${0.0})'),
    (
      'the alpha as a 0-1 fraction',
      const Color(0x80FF0000),
      'rgba(255, 0, 0, ${128 / 255})',
    ),
    (
      'channels outside the sRGB range, clamped',
      const Color.from(
        alpha: 1,
        red: 1.5,
        green: -0.5,
        blue: 0.5,
        colorSpace: ColorSpace.extendedSRGB,
      ),
      'rgba(255, 0, 128, ${1.0})',
    ),
  ]) {
    test('[ColorExtension] serializes $name', () => expect(color.toRGBA, css));
  }
}
