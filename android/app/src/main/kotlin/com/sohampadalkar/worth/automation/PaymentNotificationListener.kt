
package com.sohampadalkar.worth.automation

import android.app.Notification
import android.content.Context
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import android.util.Log
import java.util.concurrent.atomic.AtomicBoolean
import android.content.pm.ApplicationInfo

class PaymentNotificationListener :
    NotificationListenerService() {

    companion object {

        val isConnected = AtomicBoolean(false)

        private const val PREFS_NAME =
            "worth_automation"

        private const val ENABLED_KEY =
            "universal_detection_enabled_v1"

        private const val TAG = "WorthAutomation"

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

        // Ignore Worth's own notifications.
        if (sbn.packageName == packageName) return

        val notification = sbn.notification

        // Ignore grouped notification summaries.
        if (
            notification.flags and
            Notification.FLAG_GROUP_SUMMARY != 0
        ) return

        // Ignore ongoing service notifications.
        if (
            notification.flags and
            Notification.FLAG_ONGOING_EVENT != 0
        ) return

        val extras = notification.extras

        val title = extras
            .getCharSequence(Notification.EXTRA_TITLE)
            ?.toString()
            .orEmpty()

        val body = extractNotificationBody(notification)

        if (title.isBlank() && body.isBlank()) return

        val candidate =
            PaymentNotificationClassifier.classify(
                packageName = sbn.packageName,
                title = title,
                body = body,
                occurredAt = sbn.postTime
            ) ?: return

       
        val notificationIdentity =
            "${sbn.key}|$body"

        val saved = PendingPaymentStore.save(
            context = this,
            candidate = candidate,
            notificationIdentity = notificationIdentity
        )

        val isDebuggable =
            (applicationInfo.flags and
                ApplicationInfo.FLAG_DEBUGGABLE) != 0

        if (isDebuggable) {
            Log.d(
                TAG,
                if (saved) {
                    "Payment candidate saved to inbox"
                } else {
                    "Payment candidate not saved"
                }
            )
        }

    }


    @Suppress("DEPRECATION")
    private fun extractNotificationBody(
        notification: Notification
    ): String {

        val extras = notification.extras

        // 1. Extract messages from MessagingStyle.
        // Used by Google Messages and other messaging apps.
        val messageBundles = extras.getParcelableArray(
            Notification.EXTRA_MESSAGES
        )

        if (!messageBundles.isNullOrEmpty()) {

            val latestMessage = messageBundles
                .filterIsInstance<android.os.Bundle>()
                .maxByOrNull { it.getLong("time", 0L) }
                ?.getCharSequence("text")
                ?.toString()
                ?.trim()

            if (!latestMessage.isNullOrBlank()) {
                return latestMessage
            }
        }

        // 2. Extract expanded notification text.
        val bigText = extras
            .getCharSequence(Notification.EXTRA_BIG_TEXT)
            ?.toString()
            ?.trim()

        if (!bigText.isNullOrBlank()) {
            return bigText
        }

        // 3. Extract standard notification text.
        val normalText = extras
            .getCharSequence(Notification.EXTRA_TEXT)
            ?.toString()
            ?.trim()

        if (!normalText.isNullOrBlank()) {
            return normalText
        }

        // 4. Fallback for multiline notifications.
        return extras
            .getCharSequenceArray(Notification.EXTRA_TEXT_LINES)
            ?.lastOrNull()
            ?.toString()
            .orEmpty()
    }


    

}
