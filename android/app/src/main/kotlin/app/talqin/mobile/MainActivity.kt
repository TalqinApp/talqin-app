package app.talqin.mobile

import android.content.Context
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.security.MessageDigest

class MainActivity : FlutterActivity() {
    // A short pulse of the vibrator (lib/recite/haptics.dart): many phones play nothing for the system's own haptic
    // effects (the key tap, the clock tick), which Flutter's HapticFeedback uses.
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "talqin/vibrate").setMethodCallHandler { call, result ->
            val ms = (call.argument<Int>("ms") ?: 30).toLong()
            val amplitude = call.argument<Int>("amplitude") ?: 128
            val vibrator = if (Build.VERSION.SDK_INT >= 31) {
                (getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager).defaultVibrator
            } else {
                @Suppress("DEPRECATION")
                getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
            }
            if (vibrator.hasVibrator()) {
                if (Build.VERSION.SDK_INT >= 26) {
                    val a = if (vibrator.hasAmplitudeControl()) amplitude.coerceIn(1, 255) else VibrationEffect.DEFAULT_AMPLITUDE
                    vibrator.vibrate(VibrationEffect.createOneShot(ms, a))
                } else {
                    @Suppress("DEPRECATION")
                    vibrator.vibrate(ms)
                }
            }
            result.success(null)
        }
        // This phone for the free trial (lib/platform/phone.dart): a hash of Android's id for this app, never the id
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "talqin/phone").setMethodCallHandler { _, result ->
            val id = Settings.Secure.getString(contentResolver, Settings.Secure.ANDROID_ID) ?: ""
            if (id.isEmpty()) {
                result.success(null)
            } else {
                val hash = MessageDigest.getInstance("SHA-256").digest("talqin-phone:$id".toByteArray())
                result.success(hash.joinToString("") { "%02x".format(it) })
            }
        }
    }
}
