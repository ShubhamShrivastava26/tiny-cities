import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_scene/scene.dart' show ReducedMotionPolicy, SceneView;
import 'package:material_ui/material_ui.dart';

import '../core/camera_rig.dart';
import '../core/motion.dart';
import 'city_scene.dart';

/// Where a tap points into the city: a place and a direction.
typedef TapIntoCity = void Function(
  (double, double, double) from,
  (double, double, double) towards,
);

/// Draws a [scene] and hands every touch to [motion].
class CityView extends StatefulWidget {
  const CityView({
    super.key,
    required this.scene,
    required this.motion,
    required this.onTick,
    required this.cameraDistance,
    this.onTap,
    this.touch = true,
  });

  final CityScene scene;
  final CityMotion motion;

  /// Runs before every frame.
  final void Function(Duration elapsed, double dt) onTick;

  /// How much further away than usual the camera is, asked for every frame.
  final double Function() cameraDistance;

  final TapIntoCity? onTap;
  final bool touch;

  @override
  State<CityView> createState() => _CityViewState();
}

class _CityViewState extends State<CityView> {
  CityMotion get _motion => widget.motion;

  static double _seconds(PointerEvent event) =>
      event.timeStamp.inMicroseconds / 1e6;

  void _onSignal(PointerSignalEvent event) {
    if (event is PointerScaleEvent) {
      _motion.zoomBy(event.scale);
    } else if (event is PointerScrollEvent &&
        (HardwareKeyboard.instance.isControlPressed ||
            HardwareKeyboard.instance.isMetaPressed)) {
      _motion.zoomBy(math.exp(-event.scrollDelta.dy * 0.008));
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowLeft:
        _motion.turnBy(-1);
      case LogicalKeyboardKey.arrowRight:
        _motion.turnBy(1);
      case LogicalKeyboardKey.add || LogicalKeyboardKey.equal:
        _motion.zoomBy(1.3);
      case LogicalKeyboardKey.minus:
        _motion.zoomBy(1 / 1.3);
      default:
        return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  CameraRig _rig(BoxConstraints box) => CameraRig(
    box.maxWidth / box.maxHeight,
    zoom: _motion.zoom,
    shift: _motion.shift,
    tilt: _motion.tilt,
    away: widget.cameraDistance(),
  );

  void _onUp(PointerUpEvent event, BoxConstraints box) {
    if (!_motion.release(event.pointer, _seconds(event))) return;
    final rig = _rig(box), yaw = _motion.yaw;
    final Offset(:dx, :dy) = event.localPosition;
    widget.onTap?.call(
      rig.positionAt(yaw),
      rig.directionAt(
        dx / box.maxWidth * 2 - 1,
        1 - dy / box.maxHeight * 2,
        yaw,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final motion = _motion..resize(box.maxWidth, box.maxHeight);
        final view = SceneView(
          widget.scene.scene,
          cameraBuilder: (_) => widget.scene.camera(
            _rig(box),
            motion.yaw,
            box.maxHeight * MediaQuery.devicePixelRatioOf(context),
          ),
          onTick: widget.onTick,
          // Prepares every shader before the first picture, or the first
          // use of each would freeze it.
          warmUp: true,
          reducedMotion: ReducedMotionPolicy.ignore,
        );
        if (!widget.touch) return view;
        return Focus(
          autofocus: true,
          onKeyEvent: _onKey,
          child: Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (e) => motion.press(
              e.pointer,
              e.localPosition.dx,
              e.localPosition.dy,
              _seconds(e),
            ),
            onPointerMove: (e) => motion.move(
              e.pointer,
              e.localPosition.dx,
              e.localPosition.dy,
              _seconds(e),
              mouse: e.kind == PointerDeviceKind.mouse,
            ),
            onPointerUp: (e) => _onUp(e, box),
            onPointerCancel: (e) =>
                motion.release(e.pointer, _seconds(e), cancelled: true),
            onPointerSignal: _onSignal,
            child: view,
          ),
        );
      },
    );
  }
}
