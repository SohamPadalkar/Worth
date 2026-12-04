package com.sohampadalkar.worth.automation

import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.content.Context
import java.util.concurrent.atomic.AtomicBoolean

class PaymentNotificationListener : NotificationListenerService() {

    companion object {
        val isConnected = AtomicBoolean(false)

        private val supportedPackages = setOf(
            "com.google.android.apps.nbu.paisa.user",
            "com.phonepe.app",
            "net.one97.paytm",
            "in.org.npci.upiapp",
            "com.dreamplug.androidapp",
            "in.amazon.mShop.android.shopping"
        )

        private const val PREFS_NAME = "worth_automation"
        private const val ENABLED_KEY = "detection_enabled"

        fun isDetectionEnabled(context: Context): Boolean {
            return context.getSharedPreferences(
                PREFS_NAME,
                Context.MODE_PRIVATE
            ).getBoolean(ENABLED_KEY, false)
        }

        fun setDetectionEnabled(
            context: Context,
            enabled: Boolean
        ) {
            context.getSharedPreferences(
                PREFS_NAME,
                Context.MODE_PRIVATE
            ).edit()
                .putBoolean(ENABLED_KEY, enabled)
                .apply()
        }
    }

    override fun onListenerConnected() {
        super.onListenerConnected()
        isConnected.set(true)
    }

    override fun onListenerDisconnected() {
        isConnected.set(false)
        super.onListenerDisconnected()
    }

    override fun onDestroy() {
        isConnected.set(false)
        super.onDestroy()
    }

    override fun onNotificationPosted(
        sbn: StatusBarNotification?
    ) {
        if (sbn == null) return

        if (!isDetectionEnabled(this)) return

        if (sbn.packageName !in supportedPackages) return

        // Payment extraction will be implemented
        // in the next milestone.
        //
        // Do not log or persist raw notification content.
    }
}