package com.ganpan.ganpan

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private lateinit var hyModels: HyModelBridge
    private lateinit var hyAiPack: HyAiPackBridge
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        hyModels = HyModelBridge(this, flutterEngine.dartExecutor.binaryMessenger)
        hyAiPack = HyAiPackBridge(this, flutterEngine.dartExecutor.binaryMessenger)
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: android.content.Intent?) {
        if (::hyModels.isInitialized && hyModels.onActivityResult(requestCode, resultCode, data)) return
        if (::hyAiPack.isInitialized && hyAiPack.onActivityResult(requestCode, resultCode, data)) return
        super.onActivityResult(requestCode, resultCode, data)
    }
}
