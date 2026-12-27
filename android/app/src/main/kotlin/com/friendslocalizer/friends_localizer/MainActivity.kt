package com.friendslocalizer.friends_localizer

import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var linkChannel: MethodChannel? = null

    /** Lien d'invitation (fl://join#…) qui a lancé l'app, remis une seule fois à Dart. */
    private var initialLink: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        initialLink = linkOf(intent)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        flutterEngine.plugins.add(BleMeshPlugin())
        // Vibration « tu y es » de l'alerte de proximité (lib/ui/haptics.dart).
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "fl/haptics")
            .setMethodCallHandler { call, result ->
                if (call.method == "arrived") {
                    vibrateArrived()
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
        linkChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "fl/link").also {
            it.setMethodCallHandler { call, result ->
                if (call.method == "initial") {
                    result.success(initialLink)
                    initialLink = null
                } else {
                    result.notImplemented()
                }
            }
        }
    }

    /** App déjà ouverte : le lien arrive ici (launchMode singleTop). */
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        linkOf(intent)?.let { linkChannel?.invokeMethod("link", it) }
    }

    /** Deux impulsions nettes. Sans effet si le téléphone n'a pas de vibreur. */
    private fun vibrateArrived() {
        try {
            val vibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                (getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager).defaultVibrator
            } else {
                @Suppress("DEPRECATION")
                getSystemService(Context.VIBRATOR_SERVICE) as Vibrator
            }
            val pattern = longArrayOf(0, 180, 120, 180)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                vibrator.vibrate(VibrationEffect.createWaveform(pattern, -1))
            } else {
                @Suppress("DEPRECATION")
                vibrator.vibrate(pattern, -1)
            }
        } catch (_: Exception) {
            // pas de vibreur, ou refusé par le système : on n'insiste pas
        }
    }

    private fun linkOf(i: Intent?): String? =
        if (i?.action == Intent.ACTION_VIEW && i.data?.scheme == "fl") i.dataString else null
}
