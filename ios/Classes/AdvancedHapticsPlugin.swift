import Flutter
import UIKit

public class NativeHapticsPlugin: NSObject, FlutterPlugin {
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "native_haptics", binaryMessenger: registrar.messenger())
    let instance = NativeHapticsPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getHapticCapabilities":
      result(["primitives": [String](), "envelope": NSNull()] as [String: Any])
    case "playComposition", "playWaveformEnvelope":
      result(FlutterError(code: "unsupported", message: "This effect requires Android", details: nil))
    case "getPlatformVersion":
      result("iOS " + UIDevice.current.systemVersion)
    case "heavyImpact":
      let generator = UIImpactFeedbackGenerator(style: .heavy)
      generator.prepare()
      generator.impactOccurred()
      result(nil)
    case "mediumImpact":
      let generator = UIImpactFeedbackGenerator(style: .medium)
      generator.prepare()
      generator.impactOccurred()
      result(nil)
    case "lightImpact":
      let generator = UIImpactFeedbackGenerator(style: .light)
      generator.prepare()
      generator.impactOccurred()
      result(nil)
    case "selectionClick":
      let generator = UISelectionFeedbackGenerator()
      generator.prepare()
      generator.selectionChanged()
      result(nil)
    case "segmentTick", "segmentFrequentTick":
      let generator = UISelectionFeedbackGenerator()
      generator.prepare()
      generator.selectionChanged()
      result(nil)
    case "lowTick", "thud", "bounceOnce":
      let args = call.arguments as? [String: Any]
      let defaultScale = call.method == "lowTick" ? 0.4 : (call.method == "thud" ? 0.5 : 1.0)
      let scale = (args?["scale"] as? NSNumber)?.doubleValue ?? defaultScale
      guard scale.isFinite && (0.0...1.0).contains(scale) else {
        result(FlutterError(code: "invalid_scale", message: "Scale must be between 0 and 1", details: nil))
        return
      }
      let generator = UIImpactFeedbackGenerator(style: call.method == "lowTick" ? .light : .heavy)
      generator.prepare()
      generator.impactOccurred(intensity: CGFloat(scale))
      result(nil)
    case "success":
      let generator = UINotificationFeedbackGenerator()
      generator.prepare()
      generator.notificationOccurred(.success)
      result(nil)
    case "warning":
      let generator = UINotificationFeedbackGenerator()
      generator.prepare()
      generator.notificationOccurred(.warning)
      result(nil)
    case "error":
      let generator = UINotificationFeedbackGenerator()
      generator.prepare()
      generator.notificationOccurred(.error)
      result(nil)
    case "vibratePattern", "vibrateWithAmplitude":
      // Not supported on iOS
      result(FlutterMethodNotImplemented)
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
