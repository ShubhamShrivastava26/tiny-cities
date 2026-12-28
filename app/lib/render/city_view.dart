import 'package:flutter_scene/scene.dart' show ReducedMotionPolicy, SceneView;
import 'package:material_ui/material_ui.dart';

import '../core/camera_rig.dart';
import '../core/motion.dart';
import 'city_scene.dart';

/// Draws a [scene] and turns it with the finger.
class CityView extends StatefulWidget {
  const CityView({
    super.key,
    required this.scene,
    required this.motion,
    required this.onTick,
    this.touch = true,
    this.zoom = 1,
    this.shift = 0,
  });

  final CityScene scene;
  final TurnMotion motion;

  /// Runs before every frame.
  final void Function(Duration elapsed, double dt) onTick;
  final bool touch;
  final double zoom, shift;

  @override
  State<CityView> createState() => _CityViewState();
}

class _CityViewState extends State<CityView> {
  Duration? _lastMove;

  @override
  Widget build(BuildContext context) {
    final motion = widget.motion;
    return LayoutBuilder(
      builder: (context, box) {
        final rig = CameraRig(
          box.maxWidth / box.maxHeight,
          zoom: widget.zoom,
          shift: widget.shift,
        );
        return GestureDetector(
          onHorizontalDragStart: !widget.touch
              ? null
              : (details) {
                  _lastMove = details.sourceTimeStamp;
                  motion.press();
                },
          onHorizontalDragUpdate: (details) {
            final now = details.sourceTimeStamp;
            final last = _lastMove;
            final dt = now == null || last == null
                ? 1 / 60
                : (now - last).inMicroseconds / 1e6;
            _lastMove = now;
            motion.drag(
              details.primaryDelta! / box.maxWidth,
              dt,
              slim: rig.slim,
            );
          },
          onHorizontalDragEnd: (details) =>
              motion.release(stopped: details.primaryVelocity == 0),
          onHorizontalDragCancel: () => motion.release(stopped: true),
          child: SceneView(
            widget.scene.scene,
            cameraBuilder: (_) => widget.scene.camera(rig, motion.yaw),
            onTick: widget.onTick,
            // Prepares every shader before the first picture, or the first
            // use of each would freeze it.
            warmUp: true,
            reducedMotion: ReducedMotionPolicy.ignore,
          ),
        );
      },
    );
  }
}
