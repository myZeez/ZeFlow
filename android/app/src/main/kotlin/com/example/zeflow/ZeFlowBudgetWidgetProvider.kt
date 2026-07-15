package com.example.zeflow

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.widget.RemoteViews
import org.json.JSONObject

class ZeFlowBudgetWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        appWidgetIds.forEach { widgetId ->
            updateWidget(context, appWidgetManager, widgetId)
        }
    }

    companion object {
        fun updateAll(context: Context) {
            val appWidgetManager = AppWidgetManager.getInstance(context)
            val widgetIds = appWidgetManager.getAppWidgetIds(
                ComponentName(context, ZeFlowBudgetWidgetProvider::class.java),
            )
            widgetIds.forEach { widgetId ->
                updateWidget(context, appWidgetManager, widgetId)
            }
        }

        private fun updateWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            widgetId: Int,
        ) {
            val snapshot = ZeFlowWidgetSnapshot.from(context)
            val views = RemoteViews(context.packageName, R.layout.zeflow_budget_widget)
            views.setTextViewText(R.id.widget_budget, formatRupiah(snapshot.budget))
            views.setTextViewText(R.id.widget_remaining, "Sisa ${formatRupiah(snapshot.remaining)}")
            views.setTextViewText(R.id.widget_month, snapshot.monthLabel)
            val quickExpenseIntent = PendingIntent.getActivity(
                context,
                9201,
                Intent(context, MainActivity::class.java)
                    .setAction(MainActivity.ACTION_OPEN_QUICK_EXPENSE)
                    .addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP),
                PendingIntent.FLAG_UPDATE_CURRENT or immutableFlag(),
            )
            views.setOnClickPendingIntent(R.id.widget_expense_name, quickExpenseIntent)
            views.setOnClickPendingIntent(R.id.widget_expense_amount, quickExpenseIntent)
            views.setOnClickPendingIntent(R.id.widget_expense_category, quickExpenseIntent)
            views.setOnClickPendingIntent(
                R.id.widget_add_expense,
                quickExpenseIntent,
            )
            appWidgetManager.updateAppWidget(widgetId, views)
        }

        private fun formatRupiah(value: Int): String {
            val grouped = kotlin.math.abs(value)
                .toString()
                .reversed()
                .chunked(3)
                .joinToString(".")
                .reversed()
            return "${if (value < 0) "-" else ""}Rp$grouped"
        }

        private fun immutableFlag(): Int {
            return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                PendingIntent.FLAG_IMMUTABLE
            } else {
                0
            }
        }
    }
}

data class ZeFlowWidgetSnapshot(
    val budget: Int,
    val spent: Int,
    val remaining: Int,
    val monthLabel: String,
) {
    companion object {
        fun from(context: Context): ZeFlowWidgetSnapshot {
            val raw = context
                .getSharedPreferences("zeflow_native_bridge", Context.MODE_PRIVATE)
                .getString("zeflow_data_v1", null)
                ?: context
                    .getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
                    .getString("flutter.zeflow_data_v1", null)

            val json = runCatching { JSONObject(raw ?: "{}") }.getOrDefault(JSONObject())
            val budget = json.optInt("budget", 0)
            val monthlyBalance = json.optInt("monthlyBalance", 0)
            val expenses = json.optJSONArray("expenses")
            var spent = 0
            var bankSpent = 0
            if (expenses != null) {
                for (index in 0 until expenses.length()) {
                    val expense = expenses.optJSONObject(index)
                    val amount = expense?.optInt("amount", 0) ?: 0
                    spent += amount
                    if (expense?.optString("source", "bank") != "cash") {
                        bankSpent += amount
                    }
                }
            }

            return ZeFlowWidgetSnapshot(
                budget = budget,
                spent = spent,
                remaining = monthlyBalance - bankSpent,
                monthLabel = monthLabel(json.optString("currentMonthKey")),
            )
        }

        private fun monthLabel(monthKey: String): String {
            val parts = monthKey.split("-")
            if (parts.size != 2) {
                return "Bulan ini"
            }
            val monthIndex = parts[1].toIntOrNull()?.minus(1) ?: return "Bulan ini"
            val months = listOf(
                "Jan", "Feb", "Mar", "Apr", "Mei", "Jun",
                "Jul", "Agu", "Sep", "Okt", "Nov", "Des",
            )
            return "${months.getOrElse(monthIndex) { "Bulan" }} ${parts[0]}"
        }
    }
}
