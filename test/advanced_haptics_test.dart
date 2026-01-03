import 'package:flutter_test/flutter_test.dart';
import 'package:native_haptics/native_haptics.dart';
import 'package:native_haptics/native_haptics_platform_interface.dart';
import 'package:native_haptics/native_haptics_method_channel.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockNativeHapticsPlatform
    with MockPlatformInterfaceMixin
    implements NativeHapticsPlatform {
  @override
  Future<String?> getPlatformVersion() => Future.value('42');

  @override
  Future<void> lightImpact() async {}

  @override
  Future<void> mediumImpact() async {}

  @override
  Future<void> heavyImpact() async {}

  @override
  Future<void> selectionClick() async {}

  @override
  Future<void> success() async {}

  @override
  Future<void> warning() async {}

  @override
  Future<void> error() async {}

  Future<void> customImpact({
    required int intensity,
    required int sharpness,
  }) async {}

  @override
  Future<void> vibratePattern({
    List<int>? amplitudes,
    required List<int> pattern,
    bool repeat = false,
  }) async {}

  @override
  Future<void> vibrateWithAmplitude({
    required int amplitude,
    required int duration,
  }) async {}

  @override
  Future<void> bounce() {
    // TODO: implement bounce
    throw UnimplementedError();
  }

  @override
  Future<void> bounceOnce() {
    // TODO: implement bounceOnce
    throw UnimplementedError();
  }

  @override
  Future<void> expand() {
    // TODO: implement expand
    throw UnimplementedError();
  }

  @override
  Future<void> rampUpPattern() {
    // TODO: implement rampUpPattern
    throw UnimplementedError();
  }

  @override
  Future<void> repeatingPattern() {
    // TODO: implement repeatingPattern
    throw UnimplementedError();
  }

  @override
  Future<void> resist() {
    // TODO: implement resist
    throw UnimplementedError();
  }

  @override
  Future<void> rocketLaunch() {
    // TODO: implement rocketLaunch
    throw UnimplementedError();
  }

  @override
  Future<void> spring() {
    // TODO: implement spring
    throw UnimplementedError();
  }

  @override
  Future<void> wobble() {
    // TODO: implement wobble
    throw UnimplementedError();
  }

  @override
  Future<void> wobbleOnce() {
    // TODO: implement wobbleOnce
    throw UnimplementedError();
  }
}

void main() {
  final NativeHapticsPlatform initialPlatform = NativeHapticsPlatform.instance;

  test('$MethodChannelNativeHaptics is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelNativeHaptics>());
  });

  test('getPlatformVersion', () async {
    NativeHaptics NativeHapticsPlugin = NativeHaptics();
    MockNativeHapticsPlatform fakePlatform = MockNativeHapticsPlatform();
    NativeHapticsPlatform.instance = fakePlatform;

    expect(await NativeHapticsPlugin.getPlatformVersion(), '42');
  });
}
