package com.example.zeflow

import android.content.Context
import android.content.Intent
import org.json.JSONArray
import org.json.JSONObject

object ZeFlowNotificationStore {
    const val ACTION_TRANSACTION_CAPTURED = "com.example.zeflow.TRANSACTION_CAPTURED"
    const val EXTRA_TRANSACTION = "transaction"
    private const val PREFS = "zeflow_notification_store"
    private const val PENDING_KEY = "pending_transactions"
    private const val MAX_PENDING = 80

    fun addPending(context: Context, transaction: BankTransactionCandidate) {
        val json = transaction.toJson()
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val pending = JSONArray(prefs.getString(PENDING_KEY, "[]"))
        val next = JSONArray()
        next.put(json)
        for (index in 0 until pending.length().coerceAtMost(MAX_PENDING - 1)) {
            val item = pending.getJSONObject(index)
            if (item.optString("id") != transaction.id) {
                next.put(item)
            }
        }
        prefs.edit().putString(PENDING_KEY, next.toString()).apply()

        val intent = Intent(ACTION_TRANSACTION_CAPTURED)
            .setPackage(context.packageName)
            .putExtra(EXTRA_TRANSACTION, json.toString())
        context.sendBroadcast(intent)
    }

    fun pendingCount(context: Context): Int {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        return JSONArray(prefs.getString(PENDING_KEY, "[]")).length()
    }

    fun consumePending(context: Context): List<Map<String, Any>> {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val pending = JSONArray(prefs.getString(PENDING_KEY, "[]"))
        prefs.edit().putString(PENDING_KEY, "[]").apply()

        return buildList {
            for (index in 0 until pending.length()) {
                add(decodeTransaction(pending.getJSONObject(index).toString()))
            }
        }
    }

    fun decodeTransaction(raw: String): Map<String, Any> {
        val json = JSONObject(raw)
        return mapOf(
            "id" to json.optString("id"),
            "source" to json.optString("source", "Bank"),
            "title" to json.optString("title", "Transaksi"),
            "amount" to json.optInt("amount", 0),
            "direction" to json.optString("direction", "expense"),
            "createdAtMillis" to json.optLong("createdAtMillis", System.currentTimeMillis()),
        )
    }
}
