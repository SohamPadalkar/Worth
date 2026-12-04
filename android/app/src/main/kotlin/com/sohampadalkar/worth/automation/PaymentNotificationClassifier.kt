
package com.sohampadalkar.worth.automation

import java.math.BigDecimal
import java.util.Locale

enum class PaymentDirection {
    EXPENSE,
    INCOME,
    REFUND
}

data class PaymentCandidate(
    val amountPaise: Long,
    val direction: PaymentDirection,
    val sourcePackage: String,
    val occurredAt: Long
)

object PaymentNotificationClassifier {

    private val amountPattern = Regex(
        """(?:₹|Rs\.?|INR)\s*(\d[\d,]*(?:\.\d{1,2})?)(?![\d.,])""",
        RegexOption.IGNORE_CASE
    )

    private val balancePattern = Regex(
        """\b(?:avl\.?\s*bal(?:ance)?|available\s+balance|avail\.?\s*bal(?:ance)?|closing\s+balance|remaining\s+balance|current\s+balance|a/c\s+balance)\b""",
        RegexOption.IGNORE_CASE
    )

    private val rejectionPattern = Regex(
        """\b(otp|verification code|failed|failure|declined|unsuccessful|pending|cancelled|canceled|rejected|request|requested|reminder|due|offer|coupon|discount|eligible|up to|will be|could not|not received|not paid|not debited|not credited)\b""",
        RegexOption.IGNORE_CASE
    )

    private val expensePattern = Regex(
        """\b(paid|debited|spent|sent|payment successful|payment completed|purchase successful)\b""",
        RegexOption.IGNORE_CASE
    )

    private val incomePattern = Regex(
        """\b(received|credited|deposited)\b""",
        RegexOption.IGNORE_CASE
    )

    private val refundPattern = Regex(
        """\b(refunded|refund credited|refund received|refund successful)\b""",
        RegexOption.IGNORE_CASE
    )

    private val promotionalPattern = Regex(
        """\b(earn|win|claim|unlock|save|reward points|cashback offer|cashback on|shop now|pay now|get cashback)\b""",
        RegexOption.IGNORE_CASE
    )

    fun classify(
        packageName: String,
        title: String,
        body: String,
        occurredAt: Long
    ): PaymentCandidate? {

        val text = "$title $body"
            .replace(Regex("""\s+"""), " ")
            .trim()
            .lowercase(Locale.ROOT)

        if (text.isBlank()) return null

        if (rejectionPattern.containsMatchIn(text)) {
            return null
        }

        if (promotionalPattern.containsMatchIn(text)) {
            return null
        }

        val balanceMatch = balancePattern.find(text)

        val transactionText = if (balanceMatch != null) {
            text.substring(0, balanceMatch.range.first)
        } else {
            text
        }

        val amounts = amountPattern
            .findAll(transactionText)
            .mapNotNull { match ->
                parsePaise(match.groupValues[1])
            }
            .distinct()
            .toList()

        // Multiple different amounts may represent
        // balances, fees or unrelated transactions.
        if (amounts.size != 1) return null

        val amountPaise = amounts.first()

        if (amountPaise <= 0) return null

        val isRefund =
            refundPattern.containsMatchIn(text)

        val isExpense =
            expensePattern.containsMatchIn(text)

        val isIncome =
            incomePattern.containsMatchIn(text)

        val direction = when {
            isRefund && !isExpense ->
                PaymentDirection.REFUND

            isExpense && !isIncome && !isRefund ->
                PaymentDirection.EXPENSE

            isIncome && !isExpense ->
                PaymentDirection.INCOME

            else -> return null
        }

        return PaymentCandidate(
            amountPaise = amountPaise,
            direction = direction,
            sourcePackage = packageName,
            occurredAt = occurredAt
        )
    }

    private fun parsePaise(value: String): Long? {
        return try {
            BigDecimal(value.replace(",", ""))
                .movePointRight(2)
                .longValueExact()
        } catch (_: Exception) {
            null
        }
    }
}
