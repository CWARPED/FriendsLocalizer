package com.friendslocalizer.friends_localizer

import android.content.Intent
import android.os.Bundle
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

    private fun linkOf(i: Intent?): String? =
        if (i?.action == Intent.ACTION_VIEW && i.data?.scheme == "fl") i.dataString else null
}
