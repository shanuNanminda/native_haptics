/// Android vibration primitives available in a composition.
enum HapticPrimitive { lowTick, tick, click, thud, spin, slowRise, quickFall }

/// One primitive in a composition.
class HapticPrimitiveStep {
  /// Creates a step. [delayMs] is the pause before this primitive.
  const HapticPrimitiveStep({
    required this.primitive,
    this.scale = 1.0,
    this.delayMs = 0,
  });

  final HapticPrimitive primitive;

  /// Intensity from 0.0 to 1.0.
  final double scale;

  /// Pause in milliseconds after the preceding step, or before the first.
  final int delayMs;
}

/// A target for a waveform envelope transition on Android.
class EnvelopeControlPoint {
  /// Creates a target amplitude and frequency reached after [durationMs].
  const EnvelopeControlPoint({
    required this.amplitude,
    required this.frequencyHz,
    required this.durationMs,
  });

  /// Target amplitude from 0.0 to 1.0. The last point must be 0.0.
  final double amplitude;

  /// Target frequency in hertz, within the device's supported range.
  final double frequencyHz;

  /// Transition time from the preceding point in milliseconds.
  final int durationMs;
}

/// Hardware limits for waveform envelopes on Android.
class WaveformEnvelopeInfo {
  const WaveformEnvelopeInfo({
    required this.minFrequencyHz,
    required this.maxFrequencyHz,
    required this.minControlPointDurationMs,
    required this.maxControlPointDurationMs,
    required this.maxDurationMs,
    required this.maxControlPoints,
  });

  final double minFrequencyHz;
  final double maxFrequencyHz;
  final int minControlPointDurationMs;
  final int maxControlPointDurationMs;
  final int maxDurationMs;
  final int maxControlPoints;
}

/// Available native composition primitives and waveform limits.
class HapticCapabilities {
  const HapticCapabilities({
    required this.supportedPrimitives,
    this.waveformEnvelope,
  });

  final Set<HapticPrimitive> supportedPrimitives;

  /// Null when waveform envelopes are unavailable.
  final WaveformEnvelopeInfo? waveformEnvelope;
}
