
## 0.0.1

* Initial release of native_haptics.
	- Custom haptic patterns for Android (API 26+)
	- iOS and Android impact, selection, and notification feedback
	- Easy-to-use API for common and advanced haptic effects
## 0.1.0

* Add scalable `lowTick`, `thud` and `bounceOnce` feedback.
* Add `segmentTick` and `segmentFrequentTick` with Android and iOS fallbacks.

## 0.2.0

* Add native primitive compositions with per-step intensity and delay.
* Add waveform envelopes with configurable amplitude, frequency and duration.
* Expose supported primitives and waveform limits through `getHapticCapabilities`.

