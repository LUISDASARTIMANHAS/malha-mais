package com.pingobras.malhamais.malhamais

import android.content.pm.PackageManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.pingobras.malhamais/maps"
        ).setMethodCallHandler { call, result ->
            if (call.method == "chaveConfigurada") {
                try {
                    val appInfo = packageManager.getApplicationInfo(
                        packageName,
                        PackageManager.GET_META_DATA
                    )
                    val chave = appInfo.metaData
                        ?.getString("com.google.android.geo.API_KEY")
                        ?.trim()
                    result.success(
                        !chave.isNullOrEmpty() && !chave.startsWith("\${")
                    )
                } catch (_: Exception) {
                    result.success(false)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
