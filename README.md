

# native_haptics

[![pub package](https://img.shields.io/pub/v/native_haptics.svg)](https://pub.dev/packages/native_haptics)
[![GitHub stars](https://img.shields.io/github/stars/shanuNanminda/native_haptics.svg?style=social)](https://github.com/shanuNanminda/native_haptics)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

Maintained by **Shanu Nanminda** ([shanuNanminda](https://github.com/shanuNanminda))

Advanced haptic feedback plugin for Flutter. Provides custom and platform-specific haptic patterns for Android and iOS, including advanced effects and custom vibration patterns.

## Features
- Custom haptic patterns for Android (API 26+)
- iOS and Android impact, selection, and notification feedback
- Easy-to-use API for common and advanced haptic effects

## Installation
Add this to your `pubspec.yaml`:

```yaml
dependencies:
  native_haptics: ^0.1.0
```

Then run:
```sh
flutter pub get
```

## Usage
Import the package:
```dart
import 'package:native_haptics/native_haptics.dart';
```

Trigger a simple haptic feedback:
```dart
final haptics = NativeHaptics();
await haptics.heavyImpact();
```

For scroll detents and boundaries:

```dart
await haptics.lowTick(scale: 0.3);
await haptics.thud(scale: 0.5);
await haptics.bounceOnce(scale: 0.8);
await haptics.segmentTick();
await haptics.segmentFrequentTick();
```

Scales range from 0.0 to 1.0. Android uses scalable primitives where supported
and falls back to available effects. Segment feedback uses Android's view
feedback on API 34 and later. iOS uses impact and selection feedback generators.

Trigger a custom vibration pattern (Android only):
```dart
await haptics.vibratePattern(
	pattern: [0, 100, 50, 200],
	amplitudes: [0, 255, 0, 128],
	repeat: false,
);
```


See the [API Reference](https://pub.dev/documentation/native_haptics/latest/) for all available methods.

## Example

See the [example](example/) directory for a complete sample app.

## API Reference

See the [pub.dev documentation](https://pub.dev/documentation/native_haptics/latest/) for full API details.

## Contributing
Contributions are welcome! Please open issues and submit pull requests on [GitHub](https://github.com/shanuNanminda/native_haptics).

## License
This project is licensed under the [MIT License](LICENSE).

## Links
- [Pub.dev Package](https://pub.dev/packages/native_haptics)
- [GitHub Repository](https://github.com/shanuNanminda/native_haptics)
- [Issue Tracker](https://github.com/shanuNanminda/native_haptics/issues)

