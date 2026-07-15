package com.example.zeflow

import android.app.Notification
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification
import org.json.JSONObject
import java.security.MessageDigest
import java.util.Locale

class ZeFlowNotificationListenerService : NotificationListenerService() {
    override fun onNotificationPosted(sbn: StatusBarNotification?) {
        processNotification(sbn)
    }

    override fun onListenerConnected() {
        super.onListenerConnected()
        activeService = this
        ZeFlowNotificationRebind.schedule(applicationContext)
        scanActiveNotifications()
    }

    override fun onListenerDisconnected() {
        activeService = null
        ZeFlowNotificationRebind.ensure(applicationContext)
        super.onListenerDisconnected()
    }

    private fun processNotification(sbn: StatusBarNotification?) {
        val notification = sbn ?: return
        val extras = notification.notification.extras ?: return

        val source = appLabel(notification.packageName)
        val combined = collectNotificationText(source, extras)
            .filter { it.isNotBlank() }
            .joinToString(" ")

        val transaction = BankNotificationClassifier.classify(
            packageName = notification.packageName,
            source = source,
            text = combined,
            timestamp = notification.postTime.takeIf { it > 0 } ?: System.currentTimeMillis(),
        )
        if (transaction == null) {
            return
        }

        ZeFlowNotificationStore.addPending(applicationContext, transaction)
    }

    private fun scanActiveNotifications(): Int {
        val notifications = try {
            activeNotifications
        } catch (_: Exception) {
            emptyArray()
        }

        var captured = 0
        notifications.forEach { notification ->
            val before = ZeFlowNotificationStore.pendingCount(applicationContext)
            processNotification(notification)
            if (ZeFlowNotificationStore.pendingCount(applicationContext) > before) {
                captured += 1
            }
        }
        return captured
    }

    private fun appLabel(packageName: String): String {
        return try {
            val info = packageManager.getApplicationInfo(packageName, 0)
            packageManager.getApplicationLabel(info).toString()
        } catch (_: Exception) {
            packageName
        }
    }

    private fun collectNotificationText(
        source: String,
        extras: android.os.Bundle,
    ): List<String> {
        val lines = extras.getCharSequenceArray(Notification.EXTRA_TEXT_LINES)
            ?.map { it.toString() }
            .orEmpty()

        return listOf(
            source,
            extras.getCharSequence(Notification.EXTRA_TITLE)?.toString().orEmpty(),
            extras.getCharSequence(Notification.EXTRA_TEXT)?.toString().orEmpty(),
            extras.getCharSequence(Notification.EXTRA_BIG_TEXT)?.toString().orEmpty(),
            extras.getCharSequence(Notification.EXTRA_SUB_TEXT)?.toString().orEmpty(),
            extras.getCharSequence(Notification.EXTRA_INFO_TEXT)?.toString().orEmpty(),
            extras.getCharSequence(Notification.EXTRA_SUMMARY_TEXT)?.toString().orEmpty(),
        ) + lines
    }

    companion object {
        @Volatile
        private var activeService: ZeFlowNotificationListenerService? = null

        fun isConnected(): Boolean {
            return activeService != null
        }

        fun scanCurrentNotifications(): Int {
            return activeService?.scanActiveNotifications() ?: 0
        }
    }
}

data class BankTransactionCandidate(
    val id: String,
    val source: String,
    val title: String,
    val amount: Int,
    val direction: String,
    val createdAtMillis: Long,
) {
    fun toJson(): JSONObject {
        return JSONObject()
            .put("id", id)
            .put("source", source)
            .put("title", title)
            .put("amount", amount)
            .put("direction", direction)
            .put("createdAtMillis", createdAtMillis)
    }
}

object BankNotificationClassifier {
    private val trustedSourceHints = listOf(
        "bri", "brimo", "bca", "mybca", "blu", "bni", "mandiri", "livin",
        "btn", "cimb", "octo", "jenius", "seabank", "permata", "ocbc", "uob",
        "maybank", "allo", "bank", "dana", "ovo", "gopay", "gojek",
        "shopeepay", "linkaja", "flip",
    )

    private val incomeHints = listOf(
        "dana masuk", "uang masuk", "saldo masuk", "kredit", "diterima",
        "menerima", "received", "masuk ke", "transfer masuk", "terima dana",
        "terima uang", "dana diterima", "uang diterima", "telah masuk",
        "masuk dari", "receive",
    )

    private val expenseHints = listOf(
        "dana keluar", "uang keluar", "debit", "pembayaran", "pembelian",
        "terbayar", "dibayar", "transfer ke", "sent", "payment",
        "purchase", "tarik", "penarikan", "qris", "qr", "bayar",
        "kirim", "dikirim", "transfer keluar", "keluar ke", "tagihan",
        "pengeluaran",
    )

    private val rupiahRegex = Regex(
        """(?:\brp\b|rp|(?:\bidr\b))\.?\s*([0-9][0-9.\s,]*)""",
        RegexOption.IGNORE_CASE,
    )

    fun classify(
        packageName: String,
        source: String,
        text: String,
        timestamp: Long,
    ): BankTransactionCandidate? {
        val normalized = text.lowercase(Locale("id", "ID"))
        val trustedSource = isTrustedSource(packageName, source)
        val amount = extractAmount(text) ?: return null

        if (!trustedSource) {
            return null
        }

        val direction = when {
            incomeHints.any { normalized.contains(it) } -> "income"
            expenseHints.any { normalized.contains(it) } -> "expense"
            else -> "expense"
        }
        val title = buildTitle(source, text, direction, amount)
        val id = stableId(packageName, amount, direction, timestamp, text)

        return BankTransactionCandidate(
            id = id,
            source = source,
            title = title,
            amount = amount,
            direction = direction,
            createdAtMillis = timestamp,
        )
    }

    private fun isTrustedSource(packageName: String, source: String): Boolean {
        val sourceText = "$packageName $source".lowercase(Locale("id", "ID"))
        return trustedSourceHints.any { sourceText.contains(it) }
    }

    private fun extractAmount(text: String): Int? {
        val match = rupiahRegex.find(text) ?: return null
        val rawAmount = match.groupValues[1]
            .replace(Regex("""\s+"""), "")
            .trim('.', ',')
        val lastComma = rawAmount.lastIndexOf(',')
        val lastDot = rawAmount.lastIndexOf('.')
        val lastSeparator = maxOf(lastComma, lastDot)
        val decimalDigits = rawAmount.length - lastSeparator - 1
        val amountWithoutDecimal = if (lastSeparator >= 0 && decimalDigits in 1..2) {
            rawAmount.substring(0, lastSeparator)
        } else {
            rawAmount
        }
        val digits = amountWithoutDecimal.filter { it.isDigit() }
        return digits.toIntOrNull()?.takeIf { it > 0 }
    }

    private fun buildTitle(
        source: String,
        text: String,
        direction: String,
        amount: Int,
    ): String {
        if (amount > 0) {
            return if (direction == "income") {
                "Dana masuk $source"
            } else {
                "Transaksi $source"
            }
        }

        val cleaned = text
            .replace(Regex("""\s+"""), " ")
            .trim()
            .removePrefix(source)
            .trim()

        return cleaned.takeIf { it.isNotBlank() }?.take(80) ?: "Notifikasi $source"
    }

    private fun String.take(maxLength: Int): String {
        return if (length <= maxLength) {
            this
        } else {
            substring(0, maxLength).trimEnd()
        }
    }

    private fun stableId(
        packageName: String,
        amount: Int,
        direction: String,
        timestamp: Long,
        text: String,
    ): String {
        val bucket = timestamp / 1000
        val input = "$packageName|$amount|$direction|$bucket|$text"
        val digest = MessageDigest.getInstance("SHA-256")
            .digest(input.toByteArray())
            .take(8)
            .joinToString("") { "%02x".format(it) }
        return "$bucket-$digest"
    }
}
