import 'dart:math' as math;

/// Linear RGB from a `0xRRGGBB` sRGB value, the form mesh colours use.
List<double> linearRgb(int hex) {
  double channel(int shift) {
    final v = ((hex >> shift) & 0xff) / 255;
    return v <= 0.04045
        ? v / 12.92
        : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  }

  return [channel(16), channel(8), channel(0)];
}

/// The shared colours from the design page that the test scene needs.
abstract final class Palette {
  static const paper = 0xf7f1e6;
  static const wall = 0xeadfce;
  static const stone = 0xd2c7b6;
  static const sand = 0xead2a6;
  static const ochre = 0xdfa543;
  static const coral = 0xd2714f;
  static const brick = 0xb85a45;
  static const blush = 0xf0cfbe;
  static const plum = 0x48627f;
  static const teal = 0x4f9187;
  static const glass = 0x8db4c8;
  static const road = 0xb4aea8;
  static const pave = 0xf0e7d8;

  // Kolkata's scene colours.
  static const backdrop = 0xf2e4cd;
  static const title = 0xc7a67a;
  static const slabTop = 0xecd9bb;
  static const slabMiddle = 0xe2caa5;
  static const slabBase = 0xc9ab82;
  static const shadow = 0x9a7145;
  static const occlusion = 0x8a6248;
}
