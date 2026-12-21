import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'native_haptics_platform_interface.dart';
import 'src/haptic_patterns.dart';

/// An implementation of [NativeHapticsPlatform] that uses method channels.
class MethodChannelNativeHaptics extends NativeHapticsPlatform {
  @override
  Future<HapticCapabilities> getHapticCapabilities() async {
    final data = await methodChannel.invokeMapMethod<String, dynamic>(
      'getHapticCapabilities',
    );
    final names = (data!['primitives'] as List<dynamic>).cast<String>().toSet();
    final envelope = data['envelope'] as Map<dynamic, dynamic>?;
    return HapticCapabilities(
      supportedPrimitives: Set.unmodifiable(
        HapticPrimitive.values.where((p) => names.contains(p.name)),
      ),
      waveformEnvelope: envelope == null
          ? null
          : WaveformEnvelopeInfo(
              minFrequencyHz: (envelope['minFrequencyHz'] as num).toDouble(),
              maxFrequencyHz: (envelope['maxFrequencyHz'] as num).toDouble(),
              minControlPointDurationMs:
                  envelope['minControlPointDurationMs'] as int,
              maxControlPointDurationMs:
                  envelope['maxControlPointDurationMs'] as int,
              maxDurationMs: envelope['maxDurationMs'] as int,
              maxControlPoints: envelope['maxControlPoints'] as int,
            ),
    );
  }

  @override
  Future<void> playComposition(List<HapticPrimitiveStep> steps) async {
    if (steps.isEmpty) {
      throw ArgumentError.value(steps, 'steps', 'Must not be empty');
    }
    for (final step in steps) {
      if (!step.scale.isFinite ||
          step.scale < 0 ||
          step.scale > 1 ||
          step.delayMs < 0 ||
          step.delayMs > 0x7fffffff) {
        throw ArgumentError.value(step, 'steps', 'Invalid scale or delayMs');
      }
    }
    await methodChannel.invokeMethod<void>('playComposition', {
      'steps': [
        for (final step in steps)
          {
            'primitive': step.primitive.name,
            'scale': step.scale,
            'delayMs': step.delayMs,
          },
      ],
    });
  }

  @override
  Future<void> playWaveformEnvelope(List<EnvelopeControlPoint> points) async {
    if (points.isEmpty) {
      throw ArgumentError.value(points, 'points', 'Must not be empty');
    }
    for (final point in points) {
      if (!point.amplitude.isFinite ||
          point.amplitude < 0 ||
          point.amplitude > 1 ||
          !point.frequencyHz.isFinite ||
          point.frequencyHz <= 0 ||
          point.frequencyHz > 3.4028235e38 ||
          point.durationMs <= 0) {
        throw ArgumentError.value(
          point,
          'points',
          'Invalid amplitude, frequencyHz or durationMs',
        );
      }
    }
    if (points.last.amplitude != 0) {
      throw ArgumentError.value(
        points,
        'points',
        'The final amplitude must be 0',
      );
    }
    await methodChannel.invokeMethod<void>('playWaveformEnvelope', {
      'points': [
        for (final point in points)
          {
            'amplitude': point.amplitude,
            'frequencyHz': point.frequencyHz,
            'durationMs': point.durationMs,
          },
      ],
    });
  }

  @override
  Future<void> rampUpPattern() async {
    await methodChannel.invokeMethod('rampUpPattern');
  }

  @override
  Future<void> repeatingPattern() async {
    await methodChannel.invokeMethod('repeatingPattern');
  }

  @override
  Future<void> resist() async {
    await methodChannel.invokeMethod('resist');
  }

  @override
  Future<void> expand() async {
    await methodChannel.invokeMethod('expand');
  }

  @override
  Future<void> wobble() async {
    await methodChannel.invokeMethod('wobble');
  }

  @override
  Future<void> wobbleOnce() async {
    await methodChannel.invokeMethod('wobbleOnce');
  }

  @override
  Future<void> bounce() async {
    await methodChannel.invokeMethod('bounce');
  }

  @override
  Future<void> bounceOnce({double scale = 1.0}) =>
      _scaledHaptic('bounceOnce', scale);

  @override
  Future<void> lowTick({double scale = 0.4}) => _scaledHaptic('lowTick', scale);

  @override
  Future<void> thud({double scale = 0.5}) => _scaledHaptic('thud', scale);

  Future<void> _scaledHaptic(String method, double scale) async {
    if (!scale.isFinite || scale < 0 || scale > 1) {
      throw ArgumentError.value(scale, 'scale', 'Must be between 0 and 1');
    }
    await methodChannel.invokeMethod(method, {'scale': scale});
  }

  @override
  Future<void> segmentTick() async {
    await methodChannel.invokeMethod('segmentTick');
  }

  @override
  Future<void> segmentFrequentTick() async {
    await methodChannel.invokeMethod('segmentFrequentTick');
  }

  @override
  Future<void> spring() async {
    await methodChannel.invokeMethod('spring');
  }

  @override
  Future<void> rocketLaunch() async {
    await methodChannel.invokeMethod('rocketLaunch');
  }

  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('native_haptics');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>(
      'getPlatformVersion',
    );
    return version;
  }

  @override
  Future<void> vibratePattern({
    required List<int> pattern,
    List<int>? amplitudes,
    bool repeat = false,
  }) async {
    await methodChannel.invokeMethod('vibratePattern', {
      'pattern': pattern,
      'amplitudes': amplitudes,
      'repeat': repeat,
    });
  }

  @override
  Future<void> vibrateWithAmplitude({
    required int duration,
    required int amplitude,
  }) async {
    await methodChannel.invokeMethod('vibrateWithAmplitude', {
      'duration': duration,
      'amplitude': amplitude,
    });
  }

  @override
  Future<void> heavyImpact() async {
    await methodChannel.invokeMethod('heavyImpact');
  }

  @override
  Future<void> mediumImpact() async {
    await methodChannel.invokeMethod('mediumImpact');
  }

  @override
  Future<void> lightImpact() async {
    await methodChannel.invokeMethod('lightImpact');
  }

  @override
  Future<void> selectionClick() async {
    await methodChannel.invokeMethod('selectionClick');
  }

  @override
  Future<void> success() async {
    await methodChannel.invokeMethod('success');
  }

  @override
  Future<void> warning() async {
    await methodChannel.invokeMethod('warning');
  }

  @override
  Future<void> error() async {
    await methodChannel.invokeMethod('error');
  }
}
