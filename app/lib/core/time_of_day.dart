import 'dart:math' as math;

import 'palette.dart';
import 'studio_light.dart';

enum DayTime { day, dusk, night }

/// The colours that belong to one city.
class CityColors {
  const CityColors({
    required this.backdrop,
    required this.title,
    required this.slabTop,
    required this.slabMiddle,
    required this.slabBase,
    required this.shadow,
    required this.occlusion,
    required this.water,
    required this.sky,
  });

  static const kolkata = CityColors(
    backdrop: Palette.backdrop,
    title: Palette.title,
    slabTop: Palette.slabTop,
    slabMiddle: Palette.slabMiddle,
    slabBase: Palette.slabBase,
    shadow: Palette.shadow,
    occlusion: Palette.occlusion,
    water: Palette.river,
    sky: Palette.sky,
  );

  static const jaipur = CityColors(
    backdrop: 0xf3d9cd,
    title: 0xcf9482,
    slabTop: 0xecc4b2,
    slabMiddle: 0xe0b09c,
    slabBase: 0xc48f7a,
    shadow: 0x96513f,
    occlusion: 0x8f4f40,
    water: 0x7fb0ae,
    sky: 0xfff1ea,
  );

  static const mumbai = CityColors(
    backdrop: 0xcfe0e6,
    title: 0x83a9b8,
    slabTop: 0xc0d3da,
    slabMiddle: 0xadc4cd,
    slabBase: 0x8aa7b3,
    shadow: 0x3f6374,
    occlusion: 0x4f6a78,
    water: 0x62b3cc,
    sky: 0xf3faff,
  );

  static const shimla = CityColors(
    backdrop: 0xdbe4ee,
    title: 0x97adc6,
    slabTop: 0xcbd7e4,
    slabMiddle: 0xb8c7d7,
    slabBase: 0x93a8bf,
    shadow: 0x4d6684,
    occlusion: 0x62799a,
    water: 0xa9cfe0,
    sky: 0xf7fbff,
  );

  final int backdrop, title;
  final int slabTop, slabMiddle, slabBase;
  final int shadow, occlusion, water, sky;
}

/// Everything about the light at one time of day in one city.
class LightSetting {
  LightSetting._({
    required this.sun,
    required this.sunStrength,
    required this.sky,
    required this.ground,
    required this.skyStrength,
    required this.room,
    required this.roomStrength,
    required this.shadow,
    required this.shadowStrength,
    required this.contactStrength,
    required this.glow,
    required this.glass,
    required this.water,
    required this.cut,
    required this.exposure,
    required this.backdrop,
    required this.title,
    required this.ink,
  });

  factory LightSetting.of(CityColors c, DayTime time) => switch (time) {
    DayTime.day => LightSetting._(
      sun: 0xfff0d9,
      sunStrength: 3.5,
      sky: c.sky,
      ground: c.slabTop,
      skyStrength: 0.3,
      room: StudioRoom.day(backdrop: c.backdrop, slabTop: c.slabTop),
      roomStrength: 0.6,
      shadow: c.shadow,
      shadowStrength: 0.34,
      contactStrength: 0.3,
      glow: 0,
      glass: Palette.glass,
      water: c.water,
      cut: c.slabTop,
      exposure: 1,
      backdrop: c.backdrop,
      title: c.title,
      ink: 0x3b3128,
    ),
    DayTime.dusk => LightSetting._(
      sun: 0xffb079,
      sunStrength: 2.7,
      sky: 0xffd9c9,
      ground: 0xc89aa8,
      skyStrength: 0.5,
      room: StudioRoom(
        top: 0xc9b2d8,
        horizon: 0xffc8a0,
        low: 0xd9a08c,
        panels: const [
          LightPanel([-13, 5, 5], 10, 6, 3),
        ],
        panelColor: 0xffb27a,
      ),
      roomStrength: 0.62,
      shadow: 0x7c4a52,
      shadowStrength: 0.34,
      contactStrength: 0.32,
      glow: 0.9,
      glass: 0xa9a3b8,
      water: blend(c.water, 0xd99a92, 0.45),
      cut: c.slabTop,
      exposure: 0.98,
      backdrop: blend(c.backdrop, 0xe9a58d, 0.5),
      title: blend(c.title, 0xa35f55, 0.5),
      ink: 0x4b2f2c,
    ),
    DayTime.night => LightSetting._(
      sun: 0x9db2ff,
      sunStrength: 0.95,
      sky: 0x7d8ce0,
      ground: 0x3a4070,
      skyStrength: 0.5,
      room: StudioRoom(
        top: 0x2a3566,
        horizon: 0x46518c,
        low: 0x1c2142,
        panels: const [
          LightPanel([-10, 10, 4], 7, 7, 1.4),
        ],
        panelColor: 0x9fb2ff,
      ),
      roomStrength: 0.75,
      shadow: 0x05070f,
      shadowStrength: 0.5,
      contactStrength: 0.6,
      glow: 1.35,
      glass: 0x3f4d72,
      water: blend(c.water, 0x1f2f66, 0.62),
      cut: 0x3b4468,
      exposure: 1,
      backdrop: blend(0x1d2440, c.backdrop, 0.035),
      title: blend(0x4a5586, c.title, 0.12),
      ink: 0xeef0fa,
    ),
  };

  /// The warm colour of lit windows and lamps.
  static const amber = 0xffb84f;

  final int sun;
  final double sunStrength;
  final int sky, ground;
  final double skyStrength;
  final StudioRoom room;
  final double roomStrength;
  final int shadow;
  final double shadowStrength, contactStrength;

  /// How brightly windows and lamps shine.
  final double glow;
  final int glass, water;

  /// The face of a vehicle where the slab's edge cuts it.
  final int cut;
  final double exposure;
  final int backdrop;

  /// The city's name behind the slab, and all smaller text.
  final int title, ink;

  AmbientLight get ambient => AmbientLight.from(
    room,
    roomStrength: roomStrength,
    sky: sky,
    ground: ground,
    skyStrength: skyStrength,
  );
}

/// Mixes two sRGB colours by how much light they give off.
int blend(int a, int b, double share) {
  final from = linearRgb(a), to = linearRgb(b);
  var hex = 0;
  for (var i = 0; i < 3; i++) {
    final v = from[i] + (to[i] - from[i]) * share;
    final s = v <= 0.0031308 ? v * 12.92 : 1.055 * math.pow(v, 1 / 2.4) - 0.055;
    hex = hex << 8 | (s * 255).round().clamp(0, 255);
  }
  return hex;
}
