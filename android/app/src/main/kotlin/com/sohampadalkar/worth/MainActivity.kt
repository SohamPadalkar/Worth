package com.sohampadalkar.worth

import com.sohampadalkar.worth.automation.NotificationBridge
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {

    private var notificationBridge: NotificationBridge? = null

    override fun configureFlutterEngine(
        flutterEngine: FlutterEngine
    ) {
        super.configureFlutterEngine(flutterEngine)

        notificationBridge = NotificationBridge(
            applicationContext,
            flutterEngine.dartExecutor.binaryMessenger
        )
    }

    override fun cleanUpFlutterEngine(
        flutterEngine: FlutterEngine
    ) {
        notificationBridge?.dispose()
        notificationBridge = null

        super.cleanUpFlutterEngine(flutterEngine)
    }
}