package com.galswipe.galswipe.haptics

import android.app.Activity
import android.content.Context
import android.media.AudioAttributes
import android.os.Build
import android.os.VibrationAttributes
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.provider.Settings
import android.view.HapticFeedbackConstants
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

// performHapticFeedback is weak or silent on a lot of OEM phones (Realme etc),
// so this goes through the Vibrator directly:
//   Android 12+ with primitives -> composed ticks/clicks
//   Android 10+ -> predefined effects
//   older -> short one shot pulses
// Always checks the system touch feedback setting first.
class HapticsBridge(private val activity: Activity) : MethodChannel.MethodCallHandler {

    companion object {
        const val CHANNEL = "galswipe/haptics"
    }

    private val vibrator: Vibrator? by lazy {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            activity.getSystemService(VibratorManager::class.java)?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            activity.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        }
    }

    private val hasPrimitives: Boolean by lazy {
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
            vibrator?.areAllPrimitivesSupported(
                VibrationEffect.Composition.PRIMITIVE_CLICK,
                VibrationEffect.Composition.PRIMITIVE_TICK,
                VibrationEffect.Composition.PRIMITIVE_LOW_TICK,
            ) == true
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "perform" -> result.success(perform(call.argument<String>("type") ?: ""))
            else -> result.notImplemented()
        }
    }

    private fun perform(type: String): Boolean {
        if (!touchFeedbackEnabled()) return false
        val v = vibrator
        if (v == null || !v.hasVibrator()) return performViewFallback(type)

        val effect = when {
            hasPrimitives -> composed(type)
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q -> predefined(type)
            else -> oneShot(type, v.hasAmplitudeControl())
        } ?: return false

        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                v.vibrate(effect, VibrationAttributes.createForUsage(VibrationAttributes.USAGE_TOUCH))
            } else {
                @Suppress("DEPRECATION")
                v.vibrate(
                    effect,
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build(),
                )
            }
            true
        } catch (_: Exception) {
            performViewFallback(type)
        }
    }

    private fun touchFeedbackEnabled(): Boolean = try {
        Settings.System.getInt(activity.contentResolver, Settings.System.HAPTIC_FEEDBACK_ENABLED, 1) != 0
    } catch (_: Exception) {
        true
    }

    // Android 12+
    private fun composed(type: String): VibrationEffect? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return null
        val tick = VibrationEffect.Composition.PRIMITIVE_TICK
        val lowTick = VibrationEffect.Composition.PRIMITIVE_LOW_TICK
        val click = VibrationEffect.Composition.PRIMITIVE_CLICK
        val c = VibrationEffect.startComposition()
        when (type) {
            "dragStart" -> c.addPrimitive(lowTick, 0.3f)
            "approach" -> c.addPrimitive(tick, 0.4f)
            "commit" -> c.addPrimitive(click, 0.75f)
            "release" -> c.addPrimitive(tick, 0.3f)
            "keep" -> c.addPrimitive(click, 0.55f).addPrimitive(tick, 0.5f, 45)
            "delete" -> c.addPrimitive(click, 0.9f).addPrimitive(lowTick, 0.6f, 35)
            "decide" -> c.addPrimitive(click, 0.6f)
            "undo" -> c.addPrimitive(tick, 0.5f).addPrimitive(tick, 0.5f, 60)
            "land" -> c.addPrimitive(lowTick, 0.45f)
            "success" -> c.addPrimitive(click, 0.6f).addPrimitive(click, 1f, 90)
            "reject" -> c.addPrimitive(click, 0.5f).addPrimitive(click, 0.5f, 70)
            "tap" -> c.addPrimitive(tick, 0.6f)
            "toggle" -> c.addPrimitive(click, 0.4f)
            else -> return null
        }
        return c.compose()
    }

    // Android 10+. No dragStart here, EFFECT_TICK is too strong for it
    private fun predefined(type: String): VibrationEffect? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return null
        val id = when (type) {
            "approach", "release", "tap", "land", "toggle" -> VibrationEffect.EFFECT_TICK
            "commit", "keep", "decide" -> VibrationEffect.EFFECT_CLICK
            "delete", "success" -> VibrationEffect.EFFECT_HEAVY_CLICK
            "undo", "reject" -> VibrationEffect.EFFECT_DOUBLE_CLICK
            else -> return null
        }
        return VibrationEffect.createPredefined(id)
    }

    // Android 8/9
    private fun oneShot(type: String, amplitudeControl: Boolean): VibrationEffect? {
        fun pulse(ms: Long, amplitude: Int) = VibrationEffect.createOneShot(
            ms,
            if (amplitudeControl) amplitude else VibrationEffect.DEFAULT_AMPLITUDE,
        )
        return when (type) {
            "approach", "release", "tap", "land", "toggle" ->
                if (amplitudeControl) pulse(6, 70) else null
            "commit", "keep", "decide" -> pulse(12, 150)
            "delete", "success" -> pulse(20, 230)
            "undo", "reject" -> VibrationEffect.createWaveform(longArrayOf(0, 12, 70, 12), -1)
            else -> null
        }
    }

    private fun performViewFallback(type: String): Boolean {
        val constant = when (type) {
            "commit", "keep", "delete", "decide", "success" -> HapticFeedbackConstants.CONTEXT_CLICK
            "undo", "reject" -> HapticFeedbackConstants.LONG_PRESS
            "tap", "toggle" -> HapticFeedbackConstants.KEYBOARD_TAP
            "approach", "release", "land" -> HapticFeedbackConstants.CLOCK_TICK
            else -> return false
        }
        return activity.window?.decorView?.performHapticFeedback(constant) == true
    }
}
