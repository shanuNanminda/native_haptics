import 'native_haptics_platform_interface.dart';

class NativeHaptics {
  /// Triggers a ramp-up haptic pattern (Android only).
  Future<void> rampUpPattern() {
    return NativeHapticsPlatform.instance.rampUpPattern();
  }

  /// Triggers a repeating haptic pattern (Android only).
  Future<void> repeatingPattern() {
    return NativeHapticsPlatform.instance.repeatingPattern();
  }

  /// Triggers a resist haptic effect using low ticks (Android only).
  Future<void> resist() {
    return NativeHapticsPlatform.instance.resist();
  }

  /// Triggers an expand haptic effect (rise and fall) (Android only).
  Future<void> expand() {
    return NativeHapticsPlatform.instance.expand();
  }

  /// Triggers a wobble haptic effect using spins (Android only).
  Future<void> wobble() {
    return NativeHapticsPlatform.instance.wobble();
  }

  /// Triggers a wobble haptic effect using spins (Android only).
  Future<void> wobbleOnce() {
    return NativeHapticsPlatform.instance.wobbleOnce();
  }

  /// Triggers a bounce haptic effect using thuds (Android only).
  Future<void> bounce() {
    return NativeHapticsPlatform.instance.bounce();
  }

  /// Triggers one thud with an intensity between 0.0 and 1.0.
  Future<void> bounceOnce({double scale = 1.0}) {
    return NativeHapticsPlatform.instance.bounceOnce(scale: scale);
  }

  /// Triggers a subtle tick with an intensity between 0.0 and 1.0.
  Future<void> lowTick({double scale = 0.4}) {
    return NativeHapticsPlatform.instance.lowTick(scale: scale);
  }

  /// Triggers a thud with an intensity between 0.0 and 1.0.
  Future<void> thud({double scale = 0.5}) {
    return NativeHapticsPlatform.instance.thud(scale: scale);
  }

  /// Triggers feedback when moving between discrete choices.
  Future<void> segmentTick() {
    return NativeHapticsPlatform.instance.segmentTick();
  }

  /// Triggers soft feedback for frequently spaced choices.
  Future<void> segmentFrequentTick() {
    return NativeHapticsPlatform.instance.segmentFrequentTick();
  }

  /// Triggers a spring haptic effect using envelope (Android only, API 36+).
  Future<void> spring() {
    return NativeHapticsPlatform.instance.spring();
  }

  /// Triggers a rocket launch haptic effect using waveform envelope (Android only, API 36+).
  Future<void> rocketLaunch() {
    return NativeHapticsPlatform.instance.rocketLaunch();
  }

  Future<String?> getPlatformVersion() {
    return NativeHapticsPlatform.instance.getPlatformVersion();
  }

  /// Vibrate with a custom pattern (Android only).
  ///
  /// [pattern]: A list of durations (in milliseconds) for which to turn the vibrator on or off.
  ///   The first value indicates the number of milliseconds to wait before turning the vibrator on.
  ///   Subsequent values alternate between the number of milliseconds for which to keep the vibrator on or off.
  /// [amplitudes]: (Optional) A list of amplitude values (1-255) corresponding to each duration in [pattern].
  ///   If null, the default amplitude is used. Only supported on Android API 26+.
  /// [repeat]: (Optional) Whether to repeat the vibration pattern. Default is false.
  Future<void> vibratePattern({
    required List<int> pattern,
    List<int>? amplitudes,
    bool repeat = false,
  }) {
    return NativeHapticsPlatform.instance.vibratePattern(
      pattern: pattern,
      amplitudes: amplitudes,
      repeat: repeat,
    );
  }

  /// Vibrate with a specific amplitude for a given duration (Android only).
  ///
  /// [duration]: The duration in milliseconds for which to vibrate.
  /// [amplitude]: The strength of the vibration (1-255). Only supported on Android API 26+.
  Future<void> vibrateWithAmplitude({
    required int duration,
    required int amplitude,
  }) {
    return NativeHapticsPlatform.instance.vibrateWithAmplitude(
      duration: duration,
      amplitude: amplitude,
    );
  }

  /// Trigger a heavy impact (iOS/Android)
  Future<void> heavyImpact() {
    return NativeHapticsPlatform.instance.heavyImpact();
  }

  /// Trigger a medium impact (iOS/Android)
  Future<void> mediumImpact() {
    return NativeHapticsPlatform.instance.mediumImpact();
  }

  /// Trigger a light impact (iOS/Android)
  Future<void> lightImpact() {
    return NativeHapticsPlatform.instance.lightImpact();
  }

  /// Trigger a selection click (iOS/Android)
  Future<void> selectionClick() {
    return NativeHapticsPlatform.instance.selectionClick();
  }

  /// Trigger a success notification (iOS/Android)
  Future<void> success() {
    return NativeHapticsPlatform.instance.success();
  }

  /// Trigger a warning notification (iOS/Android)
  Future<void> warning() {
    return NativeHapticsPlatform.instance.warning();
  }

  /// Trigger an error notification (iOS/Android)
  Future<void> error() {
    return NativeHapticsPlatform.instance.error();
  }
}
