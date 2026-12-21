import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'native_haptics_platform_interface.dart';

/// An implementation of [NativeHapticsPlatform] that uses method channels.
class MethodChannelNativeHaptics extends NativeHapticsPlatform {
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
