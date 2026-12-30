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

/// The shared colours from the concept.
abstract final class Palette {
  static const paper = 0xf7f1e6;
  static const wall = 0xeadfce;
  static const stone = 0xd2c7b6;
  static const sand = 0xead2a6;
  static const ochre = 0xdfa543;
  static const coral = 0xd2714f;
  static const brick = 0xb85a45;
  static const rose = 0xe2a593;
  static const blush = 0xf0cfbe;
  static const plum = 0x48627f;
  static const teal = 0x4f9187;
  static const mint = 0xa9cdbd;
  static const sage = 0x93ab74;
  static const green = 0x7aa65a;
  static const deep = 0x5a8a4c;
  static const lawn = 0xbfd197;
  static const glass = 0x8db4c8;
  static const water = 0x5ea6bd;
  static const steel = 0x9aa4b0;
  static const slate = 0x59616e;
  static const ink = 0x2b2e37;
  static const wood = 0x9c6d48;
  static const pink = 0xf0b6c2;
  static const white = 0xffffff;

  // Used by name only; nothing snaps to these.
  static const road = 0xb4aea8;
  static const pave = 0xf0e7d8;
  static const line = 0xfbf7ef;
  static const turf = 0xc3d3a0;
  static const grass = 0xaec48a;
  static const iron = 0x8f99a6;
  static const honey = 0xe6c48f;
  static const oldPink = 0xdd9484;
  static const palePink = 0xecbba9;
  static const butter = 0xecd08d;
  static const snow = 0xf4f6f9;
  static const snowShade = 0xe6ebf2;
  static const ice = 0xc4e0ee;
  static const string = 0xb29c92;
  static const firLight = 0x5d9079;
  static const firDark = 0x4c806b;

  /// The accent colours that shops, signs and cars take in turn.
  static const accents = [coral, ochre, teal, plum, sage];

  static const _shared = [
    paper, wall, stone, sand, ochre, coral, brick, rose, blush, plum, teal, //
    mint, sage, green, deep, lawn, glass, water, steel, slate, ink, wood, //
    pink, white,
  ];

  /// The shared colour nearest to [hex]. The concept draws every colour that
  /// is not named above this way, to keep the palette small.
  static int snap(int hex) {
    var nearest = hex;
    var least = 9.0;
    for (final shared in _shared) {
      double gap(int shift) =>
          (((hex >> shift) & 0xff) - ((shared >> shift) & 0xff)) / 255;
      final r = gap(16), g = gap(8), b = gap(0);
      final distance = r * r * 0.9 + g * g * 1.3 + b * b * 0.8;
      if (distance < least) {
        least = distance;
        nearest = shared;
      }
    }
    return nearest;
  }

  // Kolkata's scene colours.
  static const backdrop = 0xf2e4cd;
  static const title = 0xc7a67a;
  static const slabTop = 0xecd9bb;
  static const slabMiddle = 0xe2caa5;
  static const slabBase = 0xc9ab82;
  static const shadow = 0x9a7145;
  static const occlusion = 0x8a6248;
  static const river = 0x6fa9b3;
  static const sky = 0xfff6e6;
}
