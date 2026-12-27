// NON VÉRIFIÉ SUR APPAREIL : compile, mais le Bluetooth ne se teste qu'avec
// deux téléphones réels.
package com.friendslocalizer.friends_localizer

import android.Manifest
import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry

class BleMeshPlugin : FlutterPlugin, MethodChannel.MethodCallHandler,
    EventChannel.StreamHandler, BleMeshListener, ActivityAware,
    PluginRegistry.RequestPermissionsResultListener {

    private companion object {
        const val REQ_BLE = 4711
    }

    private lateinit var context: Context
    private var methodChannel: MethodChannel? = null
    private var eventChannel: EventChannel? = null
    private var events: EventChannel.EventSink? = null
    private val main = Handler(Looper.getMainLooper())
    private var activity: Activity? = null
    private var activityBinding: ActivityPluginBinding? = null
    private var pendingStart: MethodChannel.Result? = null

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        methodChannel = MethodChannel(binding.binaryMessenger, "fl/ble").also {
            it.setMethodCallHandler(this)
        }
        eventChannel = EventChannel(binding.binaryMessenger, "fl/ble/events").also {
            it.setStreamHandler(this)
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        methodChannel?.setMethodCallHandler(null)
        eventChannel?.setStreamHandler(null)
        BleMeshService.listener = null
        // Plus personne pour écouter : inutile de garder la radio allumée.
        context.stopService(Intent(context, BleMeshService::class.java))
    }

    // ---- Permissions (Android 12+ : Bluetooth à accorder à l'exécution) ----

    private fun neededPermissions(): Array<String> =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            arrayOf(
                Manifest.permission.BLUETOOTH_SCAN,
                Manifest.permission.BLUETOOTH_ADVERTISE,
                Manifest.permission.BLUETOOTH_CONNECT,
            )
        } else {
            arrayOf(Manifest.permission.ACCESS_FINE_LOCATION)
        }

    private fun hasPermissions(): Boolean = neededPermissions().all {
        context.checkSelfPermission(it) == PackageManager.PERMISSION_GRANTED
    }

    private fun startService(result: MethodChannel.Result) {
        try {
            BleMeshService.listener = this
            context.startForegroundService(Intent(context, BleMeshService::class.java))
            result.success(null)
        } catch (e: Exception) {
            result.error("ble_start", e.message, null)
        }
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "start" -> {
                if (hasPermissions()) {
                    startService(result)
                } else {
                    val act = activity
                    if (act == null || pendingStart != null) {
                        result.error("ble_permission", "permission Bluetooth manquante", null)
                    } else {
                        pendingStart = result
                        act.requestPermissions(neededPermissions(), REQ_BLE)
                    }
                }
            }
            "stop" -> {
                context.stopService(Intent(context, BleMeshService::class.java))
                result.success(null)
            }
            "broadcast" -> {
                val frame = call.arguments as? ByteArray
                if (frame != null) BleMeshService.instance?.broadcast(frame)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int, permissions: Array<out String>, grantResults: IntArray
    ): Boolean {
        if (requestCode != REQ_BLE) return false
        val result = pendingStart ?: return true
        pendingStart = null
        if (hasPermissions()) {
            startService(result)
        } else {
            result.error("ble_permission", "permission Bluetooth refusée", null)
        }
        return true
    }

    // ---- Suivi de l'activité (nécessaire pour demander une permission) ----

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
        activityBinding = binding
        binding.addRequestPermissionsResultListener(this)
    }

    override fun onDetachedFromActivity() {
        activityBinding?.removeRequestPermissionsResultListener(this)
        activityBinding = null
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) =
        onAttachedToActivity(binding)

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    // ---- Événements vers Dart ----

    override fun onListen(arguments: Any?, sink: EventChannel.EventSink?) { events = sink }
    override fun onCancel(arguments: Any?) { events = null }

    override fun onFrame(frame: ByteArray) {
        main.post { events?.success(mapOf("type" to "frame", "data" to frame)) }
    }

    override fun onNeighbor() {
        main.post { events?.success(mapOf("type" to "neighbor")) }
    }
}
