package com.example.tamnini

import android.content.Context
import android.media.Ringtone
import android.media.RingtoneManager
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Hosts Flutter and the small channel of the simulated call.
 *
 * "startRinging" plays the phone ringtone in a loop and starts a repeating
 * vibration. "stopRinging" stops both. The ringtone volume follows the phone
 * ring volume, so a phone on silent stays silent. Nothing is sent anywhere.
 */
class MainActivity : FlutterActivity() {
    private var ringtone: Ringtone? = null
    private var vibrator: Vibrator? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "tamnini/fake_call")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "startRinging" -> {
                        startRinging()
                        result.success(null)
                    }
                    "stopRinging" -> {
                        stopRinging()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun startRinging() {
        stopRinging()

        try {
            val uri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE)
            if (uri != null) {
                val tone = RingtoneManager.getRingtone(applicationContext, uri)
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                    tone.isLooping = true
                }
                tone.play()
                ringtone = tone
            }
        } catch (error: Exception) {
            ringtone = null
        }

        try {
            val device = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                val manager =
                    getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager
                manager.defaultVibrator
            } else {
                @Suppress("DEPRECATION")
                getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
            }
            val pattern = longArrayOf(0, 800, 600)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                device.vibrate(VibrationEffect.createWaveform(pattern, 0))
            } else {
                @Suppress("DEPRECATION")
                device.vibrate(pattern, 0)
            }
            vibrator = device
        } catch (error: Exception) {
            vibrator = null
        }
    }

    private fun stopRinging() {
        try {
            ringtone?.stop()
        } catch (error: Exception) {
            // The ringtone may already be gone.
        }
        ringtone = null

        try {
            vibrator?.cancel()
        } catch (error: Exception) {
            // The vibrator may already be gone.
        }
        vibrator = null
    }

    override fun onPause() {
        stopRinging()
        super.onPause()
    }

    override fun onDestroy() {
        stopRinging()
        super.onDestroy()
    }
}
