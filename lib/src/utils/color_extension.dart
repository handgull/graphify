import 'dart:ui' show Color;

extension ColorExtension on Color {
  /// As CSS `rgba(r, g, b, a)`, converted to sRGB: channels 0-255, alpha 0-1.
  String get toRGBA {
    final c = withValues(colorSpace: .sRGB);
    return 'rgba(${_byte(c.r)}, ${_byte(c.g)}, ${_byte(c.b)}, ${c.a})';
  }

  static int _byte(double channel) => (channel * 255).round();
}
