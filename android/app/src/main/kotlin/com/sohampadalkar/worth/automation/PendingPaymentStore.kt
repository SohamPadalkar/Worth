
package com.sohampadalkar.worth.automation

import android.content.Context
import org.json.JSONArray
import org.json.JSONObject
import java.security.MessageDigest

object PendingPaymentStore {

    private const val PREFS_NAME =
        "worth_pending_payments"

    private const val PAYMENTS_KEY =
        "pending_payments"

    private const val SEEN_KEY =
        "seen_payments"

    private const val MAX_PENDING = 500

    private const val RETENTION_MS =
        30L * 24 * 60 * 60 * 1000

    private val lock = Any()

    private fun preferences(context: Context) =
        context.getSharedPreferences(
            PREFS_NAME,
            Context.MODE_PRIVATE
        )

    fun save(
        context: Context,
        candidate: PaymentCandidate,
        notificationIdentity: String
    ): Boolean = synchronized(lock) {

        val prefs = preferences(context)

        val payments = JSONArray(
            prefs.getString(PAYMENTS_KEY, "[]") ?: "[]"
        )

        val seen = JSONObject(
            prefs.getString(SEEN_KEY, "{}") ?: "{}"
        )

        val now = System.currentTimeMillis()

        // Remove expired duplicate fingerprints.
        val keys = seen.keys()

        while (keys.hasNext()) {
            val key = keys.next()

            if (
                now - seen.optLong(key, 0L) >
                RETENTION_MS
            ) {
                keys.remove()
            }
        }

        val fingerprint = fingerprint(
            "${candidate.sourcePackage}|" +
            "$notificationIdentity|" +
            "${candidate.amountPaise}|" +
            candidate.direction.name
        )

        if (seen.has(fingerprint)) {
            return@synchronized false
        }

        // Never silently overwrite pending payments.
        if (payments.length() >= MAX_PENDING) {
            return@synchronized false
        }

        val payment = JSONObject().apply {
            put("id", fingerprint)
            put("amountPaise", candidate.amountPaise)
            put("direction", candidate.direction.name)
            put("sourcePackage", candidate.sourcePackage)
            put("occurredAt", candidate.occurredAt)
            put("detectedAt", now)
        }

        payments.put(payment)

        seen.put(fingerprint, now)

        prefs.edit()
            .putString(PAYMENTS_KEY, payments.toString())
            .putString(SEEN_KEY, seen.toString())
            .commit()
    }

    fun getPending(
        context: Context
    ): List<Map<String, Any>> = synchronized(lock) {

        val payments = JSONArray(
            preferences(context)
                .getString(PAYMENTS_KEY, "[]") ?: "[]"
        )

        val result =
            mutableListOf<Map<String, Any>>()

        for (index in 0 until payments.length()) {

            val payment =
                payments.getJSONObject(index)

            result.add(
                mapOf(
                    "id" to payment.getString("id"),

                    "amountPaise" to
                        payment.getLong("amountPaise"),

                    "direction" to
                        payment.getString("direction"),

                    "sourcePackage" to
                        payment.getString("sourcePackage"),

                    "occurredAt" to
                        payment.getLong("occurredAt"),

                    "detectedAt" to
                        payment.getLong("detectedAt")
                )
            )
        }

        result.sortedByDescending {
            it["detectedAt"] as Long
        }
    }

    fun remove(
        context: Context,
        id: String
    ): Boolean = synchronized(lock) {

        val prefs = preferences(context)

        val payments = JSONArray(
            prefs.getString(PAYMENTS_KEY, "[]") ?: "[]"
        )

        val remaining = JSONArray()

        var found = false

        for (index in 0 until payments.length()) {

            val payment =
                payments.getJSONObject(index)

            if (payment.getString("id") == id) {
                found = true
            } else {
                remaining.put(payment)
            }
        }

        if (!found) {
            return@synchronized false
        }

        prefs.edit()
            .putString(
                PAYMENTS_KEY,
                remaining.toString()
            )
            .commit()
    }

    private fun fingerprint(value: String): String {

        return MessageDigest
            .getInstance("SHA-256")
            .digest(value.toByteArray(Charsets.UTF_8))
            .joinToString("") {
                "%02x".format(it.toInt() and 0xff)
            }
    }
}
