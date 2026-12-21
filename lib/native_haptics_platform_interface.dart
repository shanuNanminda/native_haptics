import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'native_haptics_method_channel.dart';
import 'src/haptic_patterns.dart';

abstract class NativeHapticsPlatform extends PlatformInterface {
  Future<HapticCapabilities> getHapticCapabilities() {
    throw UnimplementedError(
      'getHapticCapabilities() has not been implemented.',
    );
  }

  Future<void> playComposition(List<HapticPrimitiveStep> steps) {
    throw UnimplementedError('playComposition() has not been implemented.');
  }

  Future<void> playWaveformEnvelope(List<EnvelopeControlPoint> points) {
    throw UnimplementedError(
      'playWaveformEnvelope() has not been implemented.',
    );
  }

  /// Triggers a ramp-up haptic pattern (Android only).
  Future<void> rampUpPattern() {
    throw UnimplementedError('rampUpPattern() has not been implemented.');
  }

  /// Triggers a repeating haptic pattern (Android only).
  Future<void> repeatingPattern() {
    throw UnimplementedError('repeatingPattern() has not been implemented.');
  }

  /// Triggers a resist haptic effect using low ticks (Android only).
  Future<void> resist() {
    throw UnimplementedError('resist() has not been implemented.');
  }

  /// Triggers an expand haptic effect (rise and fall) (Android only).
  Future<void> expand() {
    throw UnimplementedError('expand() has not been implemented.');
  }

  /// Triggers a wobble haptic effect using spins (Android only).
  Future<void> wobble() {
    throw UnimplementedError('wobble() has not been implemented.');
  }

  /// Triggers a wobble haptic effect once using spins (Android only).
  Future<void> wobbleOnce() {
    throw UnimplementedError('wobbleOnce() has not been implemented.');
  }

  /// Triggers a bounce haptic effect using thuds (Android only).
  Future<void> bounce() {
    throw UnimplementedError('bounce() has not been implemented.');
  }

  /// Triggers a single thud.
  Future<void> bounceOnce({double scale = 1.0}) {
    throw UnimplementedError('bounceOnce() has not been implemented.');
  }

  Future<void> lowTick({double scale = 0.4}) {
    throw UnimplementedError('lowTick() has not been implemented.');
  }

  Future<void> thud({double scale = 0.5}) {
    throw UnimplementedError('thud() has not been implemented.');
  }

  Future<void> segmentTick() {
    throw UnimplementedError('segmentTick() has not been implemented.');
  }

  Future<void> segmentFrequentTick() {
    throw UnimplementedError('segmentFrequentTick() has not been implemented.');
  }

  /// Triggers a spring haptic effect using envelope (Android only, API 36+).
  Future<void> spring() {
    throw UnimplementedError('spring() has not been implemented.');
  }

  /// Triggers a rocket launch haptic effect using waveform envelope (Android only, API 36+).
  Future<void> rocketLaunch() {
    throw UnimplementedError('rocketLaunch() has not been implemented.');
  }

  /// Constructs a NativeHapticsPlatform.
  NativeHapticsPlatform() : super(token: _token);

  static final Object _token = Object();

  static NativeHapticsPlatform _instance = MethodChannelNativeHaptics();

  /// The default instance of [NativeHapticsPlatform] to use.
  ///
  /// Defaults to [MethodChannelNativeHaptics].
  static NativeHapticsPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [NativeHapticsPlatform] when
  /// they register themselves.
  static set instance(NativeHapticsPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('getPlatformVersion() has not been implemented.');
  }

  /// Vibrate with a custom pattern (Android only).
  ///
  /// [pattern]: A list of durations (in milliseconds) for which to turn the vibrator on or off.
  /// [amplitudes]: (Optional) A list of amplitude values (1-255) corresponding to each duration in [pattern].
  /// [repeat]: (Optional) Whether to repeat the vibration pattern. Default is false.
  Future<void> vibratePattern({
    required List<int> pattern,
    List<int>? amplitudes,
    bool repeat = false,
  }) {
    throw UnimplementedError('vibratePattern() has not been implemented.');
  }

  /// Vibrate with a specific amplitude for a given duration (Android only).
  ///
  /// [duration]: The duration in milliseconds for which to vibrate.
  /// [amplitude]: The strength of the vibration (1-255).
  Future<void> vibrateWithAmplitude({
    required int duration,
    required int amplitude,
  }) {
    throw UnimplementedError(
      'vibrateWithAmplitude() has not been implemented.',
    );
  }

  Future<void> heavyImpact() {
    throw UnimplementedError('heavyImpact() has not been implemented.');
  }

  Future<void> mediumImpact() {
    throw UnimplementedError('mediumImpact() has not been implemented.');
  }

  Future<void> lightImpact() {
    throw UnimplementedError('lightImpact() has not been implemented.');
  }

  Future<void> selectionClick() {
    throw UnimplementedError('selectionClick() has not been implemented.');
  }

  Future<void> success() {
    throw UnimplementedError('success() has not been implemented.');
  }

  Future<void> warning() {
    throw UnimplementedError('warning() has not been implemented.');
  }

  Future<void> error() {
    throw UnimplementedError('error() has not been implemented.');
  }
}
