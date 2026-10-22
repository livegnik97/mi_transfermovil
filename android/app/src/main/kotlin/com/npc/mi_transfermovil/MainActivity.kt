package com.npc.mi_transfermovil

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            UssdBridge.CHANNEL_NAME
        ).setMethodCallHandler { call, result ->
            val code = call.argument<String>("code") ?: call.arguments as? String
            if (code.isNullOrBlank()) {
                result.error("invalid_code", "USSD code is required", null)
                return@setMethodCallHandler
            }
            when (call.method) {
                "sendUssd" -> UssdBridge(applicationContext).sendUssd(code, result)
                "dialUssd" -> UssdBridge(applicationContext).dialUssd(code, result)
                else -> result.notImplemented()
            }
        }
    }
}
