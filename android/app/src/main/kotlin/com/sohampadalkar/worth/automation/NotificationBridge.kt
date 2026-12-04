package com.sohampadalkar.worth.automation

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

class NotificationBridge(
    private val context: Context,
    messenger: BinaryMessenger
) {

    companion object {
        private const val CHANNEL_NAME =
            "com.sohampadalkar.worth/automation"
    }

    private val channel = MethodChannel(
        messenger,
        CHANNEL_NAME
    )

    init {
        channel.setMethodCallHandler { call, result ->

            when (call.method) {

                "hasNotificationAccess" -> {
                    result.success(hasNotificationAccess())
                }

                "openNotificationSettings" -> {
                    try {
                        val intent = Intent(
                            Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS
                        )

                        intent.addFlags(
                            Intent.FLAG_ACTIVITY_NEW_TASK
                        )

                        context.startActivity(intent)
                        result.success(true)

                    } catch (e: Exception) {
                        result.error(
                            "SETTINGS_ERROR",
                            "Unable to open notification settings",
                            null
                        )
                    }
                }

                "isListenerConnected" -> {
                    result.success(
                        PaymentNotificationListener
                            .isConnected.get()
                    )
                }

                "isDetectionEnabled" -> {
                    result.success(
                        PaymentNotificationListener
                            .isDetectionEnabled(context)
                    )
                }

                "setDetectionEnabled" -> {
                    val enabled =
                        call.argument<Boolean>("enabled")

                    if (enabled == null) {
                        result.error(
                            "INVALID_ARGUMENT",
                            "Enabled must be a boolean",
                            null
                        )
                    } else if (
                        enabled && !hasNotificationAccess()
                    ) {
                        result.error(
                            "PERMISSION_REQUIRED",
                            "Notification access is required",
                            null
                        )
                    } else {
                        PaymentNotificationListener
                            .setDetectionEnabled(
                                context,
                                enabled
                            )

                        result.success(true)
                    }
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun hasNotificationAccess(): Boolean {
        val enabledListeners = Settings.Secure.getString(
            context.contentResolver,
            "enabled_notification_listeners"
        ) ?: return false

        val component = ComponentName(
            context,
            PaymentNotificationListener::class.java
        )

        return enabledListeners
            .split(":")
            .mapNotNull {
                ComponentName.unflattenFromString(it)
            }
            .any { it == component }
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
    }
}