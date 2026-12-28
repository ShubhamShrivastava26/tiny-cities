import 'package:flutter_test/flutter_test.dart';
import 'package:tiny_cities/core/frame_stats.dart';

void main() {
  const vsync = 1000 / 60;

  test('steady new frames pass', () {
    final recorder = FrameRecorder();
    for (var i = 0; i < 600; i++) {
      recorder.tick(i * vsync, 0);
    }
    final result = recorder.finish('steady');
    expect(result.framesPerSecond, closeTo(60, 0.01));
    expect(result.repeatedFrames, 0);
    expect(result.steady60, isTrue);
  });

  test('repeated images are not counted as frames', () {
    final recorder = FrameRecorder();
    var repeats = 0;
    for (var i = 0; i < 600; i++) {
      recorder.tick(i * vsync, repeats);
      if (i.isOdd) repeats++;
    }
    final result = recorder.finish('half');
    expect(result.framesPerSecond, closeTo(30, 0.1));
    expect(result.gapMedian, closeTo(2 * vsync, 0.01));
    expect(result.steady60, isFalse);
  });

  test('a fast display still passes when images land within 60 Hz', () {
    final recorder = FrameRecorder();
    var repeats = 0;
    for (var i = 0; i < 1200; i++) {
      recorder.tick(i * vsync / 2, repeats);
      if (i.isOdd) repeats++;
    }
    expect(recorder.finish('120 Hz').steady60, isTrue);
  });

  test('regular hitches fail even with a good average', () {
    final recorder = FrameRecorder();
    var time = 0.0;
    for (var i = 0; i < 1000; i++) {
      time += i % 40 == 0 ? 50 : 1000 / 120;
      recorder.tick(time, 0);
    }
    final result = recorder.finish('hitches');
    expect(result.framesPerSecond, greaterThan(59));
    expect(result.steady60, isFalse);
  });

  test('rare long pauses are reported, though they pass', () {
    final recorder = FrameRecorder();
    var time = 0.0;
    for (var i = 0; i < 1000; i++) {
      time += i == 300 || i == 700 ? 5 * vsync : vsync;
      recorder.tick(time, 0);
    }
    final result = recorder.finish('pauses');
    expect(result.steady60, isTrue);
    expect(result.lateFrames, 2);
    expect(result.longestGapSeen, closeTo(5 * vsync, 0.01));
  });

  test('an empty run does not pass', () {
    expect(FrameRecorder().finish('empty').steady60, isFalse);
  });
}
