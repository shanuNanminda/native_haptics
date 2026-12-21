package com.example.native_haptics


import android.app.Activity
import android.annotation.TargetApi
import android.content.Context
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.view.HapticFeedbackConstants
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

/** NativeHapticsPlugin */

class NativeHapticsPlugin :
    FlutterPlugin,
    MethodCallHandler, ActivityAware {
    // The MethodChannel that will the communication between Flutter and native Android
    //
    // This local reference serves to register the plugin with the Flutter Engine and unregister it
    // when the Flutter Engine is detached from the Activity
    private lateinit var channel: MethodChannel
    private var context: Context? = null
    private var activity: Activity? = null

    override fun onAttachedToActivity(binding: ActivityPluginBinding) { activity = binding.activity }
    override fun onDetachedFromActivityForConfigChanges() { activity = null }
    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) { activity = binding.activity }
    override fun onDetachedFromActivity() { activity = null }

    private fun scaledEffect(vibrator: Vibrator?, tick: Boolean, scale: Float) {
        if (vibrator == null || !vibrator.hasVibrator()) return
        if (Build.VERSION.SDK_INT >= 30) {
            val primitive = if (tick && Build.VERSION.SDK_INT >= 31) {
                VibrationEffect.Composition.PRIMITIVE_LOW_TICK
            } else if (tick) {
                VibrationEffect.Composition.PRIMITIVE_TICK
            } else if (Build.VERSION.SDK_INT >= 31) {
                VibrationEffect.Composition.PRIMITIVE_THUD
            } else null
            if (primitive != null && vibrator.areAllPrimitivesSupported(primitive)) {
                vibrator.vibrate(VibrationEffect.startComposition().addPrimitive(primitive, scale).compose())
                return
            }
        }
        if (Build.VERSION.SDK_INT >= 29) {
            vibrator.vibrate(VibrationEffect.createPredefined(
                if (tick) VibrationEffect.EFFECT_TICK else VibrationEffect.EFFECT_HEAVY_CLICK
            ))
        } else if (Build.VERSION.SDK_INT >= 26 && vibrator.hasAmplitudeControl()) {
            vibrator.vibrate(VibrationEffect.createOneShot(if (tick) 10L else 30L, (scale * 254 + 1).toInt()))
        } else {
            vibrator.vibrate(if (tick) 10L else 30L)
        }
    }

    private fun integer(value: Any?, name: String): Long {
        require(value is Int || value is Long) { "$name must be an integer" }
        return (value as Number).toLong()
    }

    @TargetApi(30)
    private fun primitiveId(name: Any?): Int = when (name) {
        "tick" -> VibrationEffect.Composition.PRIMITIVE_TICK
        "click" -> VibrationEffect.Composition.PRIMITIVE_CLICK
        "slowRise" -> VibrationEffect.Composition.PRIMITIVE_SLOW_RISE
        "quickFall" -> VibrationEffect.Composition.PRIMITIVE_QUICK_FALL
        "lowTick", "thud", "spin" -> {
            if (Build.VERSION.SDK_INT < 31) {
                throw UnsupportedOperationException("This primitive requires Android API 31+")
            }
            when (name) {
                "lowTick" -> VibrationEffect.Composition.PRIMITIVE_LOW_TICK
                "thud" -> VibrationEffect.Composition.PRIMITIVE_THUD
                else -> VibrationEffect.Composition.PRIMITIVE_SPIN
            }
        }
        else -> throw IllegalArgumentException("Unknown primitive")
    }

    @TargetApi(36)
    private fun envelopeInfo(vibrator: Vibrator): Map<String, Any>? {
        if (!vibrator.areEnvelopeEffectsSupported()) return null
        val profile = vibrator.frequencyProfile ?: return null
        val limits = vibrator.envelopeEffectInfo ?: return null
        return mapOf(
            "minFrequencyHz" to profile.minFrequencyHz.toDouble(),
            "maxFrequencyHz" to profile.maxFrequencyHz.toDouble(),
            "minControlPointDurationMs" to limits.minControlPointDurationMillis,
            "maxControlPointDurationMs" to limits.maxControlPointDurationMillis,
            "maxDurationMs" to limits.maxDurationMillis,
            "maxControlPoints" to limits.maxSize
        )
    }

    @TargetApi(30)
    private fun hapticCapabilities(vibrator: Vibrator?): Map<String, Any?> {
        if (vibrator == null || !vibrator.hasVibrator() || Build.VERSION.SDK_INT < 30) {
            return mapOf("primitives" to emptyList<String>(), "envelope" to null)
        }
        val names = mutableListOf("tick", "click", "slowRise", "quickFall")
        if (Build.VERSION.SDK_INT >= 31) names.addAll(listOf("lowTick", "thud", "spin"))
        val supported = names.filter { vibrator.areAllPrimitivesSupported(primitiveId(it)) }
        val envelope = if (Build.VERSION.SDK_INT >= 36) envelopeInfo(vibrator) else null
        return mapOf("primitives" to supported, "envelope" to envelope)
    }

    @TargetApi(30)
    private fun buildComposition(call: MethodCall, vibrator: Vibrator): VibrationEffect {
        val steps = call.argument<List<*>>("steps")
        require(!steps.isNullOrEmpty()) { "steps must not be empty" }
        val composition = VibrationEffect.startComposition()
        val primitives = mutableSetOf<Int>()
        for (item in steps) {
            val step = item as? Map<*, *> ?: throw IllegalArgumentException("Invalid step")
            val primitive = primitiveId(step["primitive"])
            val scale = (step["scale"] as? Number)?.toDouble()
                ?: throw IllegalArgumentException("Invalid scale")
            val delay = integer(step["delayMs"], "delayMs")
            require(scale.isFinite() && scale in 0.0..1.0) { "scale must be between 0 and 1" }
            require(delay in 0..Int.MAX_VALUE.toLong()) { "delayMs is out of range" }
            primitives.add(primitive)
            composition.addPrimitive(primitive, scale.toFloat(), delay.toInt())
        }
        if (!vibrator.areAllPrimitivesSupported(*primitives.toIntArray())) {
            throw UnsupportedOperationException("The vibrator does not support every requested primitive")
        }
        return composition.compose()
    }

    @TargetApi(36)
    private fun buildWaveformEnvelope(call: MethodCall, vibrator: Vibrator): VibrationEffect {
        if (!vibrator.areEnvelopeEffectsSupported()) {
            throw UnsupportedOperationException("The vibrator does not support envelope effects")
        }
        val profile = vibrator.frequencyProfile
            ?: throw UnsupportedOperationException("The vibrator does not support frequency control")
        val limits = vibrator.envelopeEffectInfo
            ?: throw UnsupportedOperationException("Envelope limits are unavailable")
        val points = call.argument<List<*>>("points")
        require(!points.isNullOrEmpty()) { "points must not be empty" }
        require(points.size <= limits.maxSize) { "Too many control points for this vibrator" }
        val builder = VibrationEffect.WaveformEnvelopeBuilder()
        var totalDuration = 0L
        var lastAmplitude = 0.0
        for (item in points) {
            val point = item as? Map<*, *> ?: throw IllegalArgumentException("Invalid control point")
            val amplitude = (point["amplitude"] as? Number)?.toDouble()
                ?: throw IllegalArgumentException("Invalid amplitude")
            val frequency = (point["frequencyHz"] as? Number)?.toDouble()
                ?: throw IllegalArgumentException("Invalid frequencyHz")
            val duration = integer(point["durationMs"], "durationMs")
            require(amplitude.isFinite() && amplitude in 0.0..1.0) { "amplitude must be between 0 and 1" }
            require(frequency.isFinite() && frequency > 0 &&
                frequency.toFloat() in profile.minFrequencyHz..profile.maxFrequencyHz) {
                "frequencyHz is outside the vibrator's supported range"
            }
            require(duration in limits.minControlPointDurationMillis..limits.maxControlPointDurationMillis &&
                duration > 0 && duration <= limits.maxDurationMillis - totalDuration) {
                "durationMs exceeds the vibrator's envelope limits"
            }
            totalDuration += duration
            lastAmplitude = amplitude
            builder.addControlPoint(amplitude.toFloat(), frequency.toFloat(), duration)
        }
        require(lastAmplitude == 0.0) { "The final amplitude must be 0" }
        return builder.build()
    }

    private fun playAdvancedEffect(call: MethodCall, result: Result, vibrator: Vibrator?) {
        try {
            if (vibrator == null || !vibrator.hasVibrator()) {
                throw UnsupportedOperationException("No vibrator is available")
            }
            val effect = if (call.method == "playComposition") {
                if (Build.VERSION.SDK_INT < 30) {
                    throw UnsupportedOperationException("Compositions require Android API 30+")
                }
                buildComposition(call, vibrator)
            } else {
                if (Build.VERSION.SDK_INT < 36) {
                    throw UnsupportedOperationException("Waveform envelopes require Android API 36+")
                }
                buildWaveformEnvelope(call, vibrator)
            }
            vibrator.vibrate(effect)
            result.success(null)
        } catch (e: UnsupportedOperationException) {
            result.error("unsupported", e.message, null)
        } catch (e: IllegalArgumentException) {
            result.error("invalid_arguments", e.message, null)
        } catch (e: RuntimeException) {
            result.error("playback_failed", e.message, null)
        }
    }

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "native_haptics")
        channel.setMethodCallHandler(this)
        context = flutterPluginBinding.applicationContext
    }


    override fun onMethodCall(
        call: MethodCall,
        result: Result
    ) {
        val vibrator = context?.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator

        when (call.method) {
            "getHapticCapabilities" -> result.success(hapticCapabilities(vibrator))
            "playComposition", "playWaveformEnvelope" -> playAdvancedEffect(call, result, vibrator)
            "lowTick", "thud", "bounceOnce" -> {
                val defaultScale = when (call.method) { "lowTick" -> 0.4; "thud" -> 0.5; else -> 1.0 }
                val scale = call.argument<Number>("scale")?.toDouble() ?: defaultScale
                if (!scale.isFinite() || scale < 0 || scale > 1) {
                    result.error("invalid_scale", "Scale must be between 0 and 1", null)
                } else {
                    scaledEffect(vibrator, call.method == "lowTick", scale.toFloat())
                    result.success(null)
                }
            }
            "segmentTick", "segmentFrequentTick" -> {
                val view = activity?.window?.decorView
                if (Build.VERSION.SDK_INT >= 34 && view != null) {
                    view.performHapticFeedback(if (call.method == "segmentTick") {
                        HapticFeedbackConstants.SEGMENT_TICK
                    } else HapticFeedbackConstants.SEGMENT_FREQUENT_TICK)
                } else if (Build.VERSION.SDK_INT >= 31) {
                    scaledEffect(vibrator, true, 0.4f)
                } else if (vibrator != null && Build.VERSION.SDK_INT >= 29) {
                    vibrator.vibrate(VibrationEffect.createPredefined(VibrationEffect.EFFECT_TICK))
                } else {
                    vibrator?.vibrate(10L)
                }
                result.success(null)
            }
                        "rampUpPattern" -> {
                            // Example ramp-up pattern from Android docs
                            val timings = longArrayOf(50, 50, 50, 50, 50, 100, 350, 25, 25, 25, 25, 200)
                            val amplitudes = intArrayOf(33, 51, 75, 113, 170, 255, 0, 38, 62, 100, 160, 255)
                            val repeatIndex = -1
                            if (vibrator != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                vibrator.vibrate(VibrationEffect.createWaveform(timings, amplitudes, repeatIndex))
                            }
                            result.success(null)
                        }
                        "repeatingPattern" -> {
                            // Example repeating pattern from Android docs
                            val timings = longArrayOf(50, 50, 100, 50, 50)
                            val amplitudes = intArrayOf(64, 128, 255, 128, 64)
                            val repeat = 1 // Repeat from second entry
                            if (vibrator != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                                vibrator.vibrate(VibrationEffect.createWaveform(timings, amplitudes, repeat))
                            }
                            result.success(null)
                        }
                        "resist" -> {
                            // Example: sequence of low tick primitives with increasing scale
                            if (vibrator != null && Build.VERSION.SDK_INT >= 30 /* Android 11 */) {
                                val composition = VibrationEffect.startComposition()
                                    .addPrimitive(VibrationEffect.Composition.PRIMITIVE_LOW_TICK, 0.5f)
                                    .addPrimitive(VibrationEffect.Composition.PRIMITIVE_LOW_TICK, 0.7f)
                                    .addPrimitive(VibrationEffect.Composition.PRIMITIVE_LOW_TICK, 1.0f)
                                    .compose()
                                vibrator.vibrate(composition)
                            }
                            result.success(null)
                        }
                        "expand" -> {
                            // Example: slow rise then quick fall
                            if (vibrator != null && Build.VERSION.SDK_INT >= 30) {
                                val composition = VibrationEffect.startComposition()
                                    .addPrimitive(VibrationEffect.Composition.PRIMITIVE_SLOW_RISE, 0.7f)
                                    .addPrimitive(VibrationEffect.Composition.PRIMITIVE_QUICK_FALL, 0.7f)
                                    .compose()
                                vibrator.vibrate(composition)
                            }
                            result.success(null)
                        }
                        "wobble" -> {
                            // Example: two spin primitives with random scale
                            if (vibrator != null && Build.VERSION.SDK_INT >= 30) {
                                val scale1 = 0.8f
                                val scale2 = 0.6f
                                val delayMs = 50
                                val composition = VibrationEffect.startComposition()
                                    .addPrimitive(VibrationEffect.Composition.PRIMITIVE_SPIN, scale1)
                                    .addPrimitive(VibrationEffect.Composition.PRIMITIVE_SPIN, scale2, delayMs)
                                    .compose()
                                vibrator.vibrate(composition)
                            }
                            result.success(null)
                        }
                        "wobbleOnce" -> {
                            // Example: two spin primitives with random scale
                            if (vibrator != null && Build.VERSION.SDK_INT >= 30) {
                                val scale1 = 0.8f
                                val composition = VibrationEffect.startComposition()
                                    .addPrimitive(VibrationEffect.Composition.PRIMITIVE_SPIN, scale1)
                                    .compose()
                                vibrator.vibrate(composition)
                            }
                            result.success(null)
                        }
                        "bounce" -> {
                            // Example: thud primitive with decreasing scale
                            if (vibrator != null && Build.VERSION.SDK_INT >= 30) {
                                val composition = VibrationEffect.startComposition()
                                    .addPrimitive(VibrationEffect.Composition.PRIMITIVE_THUD, 1.0f)
                                    .addPrimitive(VibrationEffect.Composition.PRIMITIVE_THUD, 0.7f, 80)
                                    .compose()
                                vibrator.vibrate(composition)
                            }
                            result.success(null)
                        }
                        "spring" -> {
                            // Example: basic envelope (API 36+)
                            if (vibrator != null && Build.VERSION.SDK_INT >= 36) {
                                val envelope = VibrationEffect.BasicEnvelopeBuilder()
                                    .setInitialSharpness(0.0f)
                                    .addControlPoint(1.0f, 1.0f, 500)
                                    .addControlPoint(0.0f, 1.0f, 100)
                                    .build()
                                vibrator.vibrate(envelope)
                            }
                            result.success(null)
                        }
                        "rocketLaunch" -> {
                            // Example: waveform envelope (API 36+)
                            if (vibrator != null && Build.VERSION.SDK_INT >= 36) {
                                val envelope = VibrationEffect.WaveformEnvelopeBuilder()
                                    .addControlPoint(1.0f, 60f, 50)
                                    .addControlPoint(1.0f, 120f, 100)
                                    .addControlPoint(1.0f, 120f, 200)
                                    .addControlPoint(0.0f, 60f, 50)
                                    .build()
                                vibrator.vibrate(envelope)
                            }
                            result.success(null)
                        }
            "getPlatformVersion" -> {
                result.success("Android ${Build.VERSION.RELEASE}")
            }
            "vibratePattern" -> {
                val pattern = (call.argument<List<Int>>("pattern") ?: listOf()).map { it.toLong() }.toLongArray()
                val amplitudes = call.argument<List<Int>>("amplitudes")?.toIntArray()
                val repeatBool = call.argument<Boolean>("repeat") ?: false
                val repeat = if (repeatBool) 0 else -1
                if (vibrator != null) {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        val effect = if (amplitudes != null) {
                            VibrationEffect.createWaveform(pattern, amplitudes, repeat)
                        } else {
                            VibrationEffect.createWaveform(pattern, repeat)
                        }
                        vibrator.vibrate(effect)
                    } else {
                        vibrator.vibrate(pattern, repeat)
                    }
                }
                result.success(null)
            }
            "vibrateWithAmplitude" -> {
                val duration = call.argument<Int>("duration") ?: 100
                val amplitude = call.argument<Int>("amplitude") ?: 255
                if (vibrator != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    val effect = VibrationEffect.createOneShot(duration.toLong(), amplitude)
                    vibrator.vibrate(effect)
                } else {
                    vibrator?.vibrate(duration.toLong())
                }
                result.success(null)
            }
            "heavyImpact" -> {
                if (vibrator != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    vibrator.vibrate(VibrationEffect.createPredefined(VibrationEffect.EFFECT_HEAVY_CLICK))
                } else {
                    vibrator?.vibrate(50)
                }
                result.success(null)
            }
            "mediumImpact" -> {
                if (vibrator != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    vibrator.vibrate(VibrationEffect.createPredefined(VibrationEffect.EFFECT_CLICK))
                } else {
                    vibrator?.vibrate(30)
                }
                result.success(null)
            }
            "lightImpact" -> {
                if (vibrator != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    vibrator.vibrate(VibrationEffect.createPredefined(VibrationEffect.EFFECT_TICK))
                } else {
                    vibrator?.vibrate(10)
                }
                result.success(null)
            }
            "selectionClick" -> {
                if (vibrator != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    vibrator.vibrate(VibrationEffect.createPredefined(VibrationEffect.EFFECT_TICK))
                } else {
                    vibrator?.vibrate(10)
                }
                result.success(null)
            }
            "success" -> {
                if (vibrator != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    vibrator.vibrate(VibrationEffect.createPredefined(VibrationEffect.EFFECT_DOUBLE_CLICK))
                } else {
                    vibrator?.vibrate(40)
                }
                result.success(null)
            }
            "warning" -> {
                if (vibrator != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    vibrator.vibrate(VibrationEffect.createPredefined(VibrationEffect.EFFECT_HEAVY_CLICK))
                } else {
                    vibrator?.vibrate(60)
                }
                result.success(null)
            }
            "error" -> {
                if (vibrator != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    vibrator.vibrate(VibrationEffect.createPredefined(VibrationEffect.EFFECT_DOUBLE_CLICK))
                } else {
                    vibrator?.vibrate(80)
                }
                result.success(null)
            }
            else -> {
                result.notImplemented()
            }
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }
}
