package com.example.zeflow

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.SystemClock
import android.service.notification.NotificationListenerService

class ZeFlowNotificationRebindReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context?, intent: Intent?) {
        val appContext = context?.applicationContext ?: return
        ZeFlowNotificationRebind.ensure(appContext)
        ZeFlowNotificationListenerService.scanCurrentNotifications()
    }
}

object ZeFlowNotificationRebind {
    private const val ACTION_REBIND = "com.example.zeflow.REBIND_NOTIFICATION_LISTENER"
    private const val REQUEST_CODE = 7301
    private const val INTERVAL_MILLIS = 2L * 60L * 1000L
    private const val MIN_COMPONENT_REFRESH_MILLIS = 10L * 60L * 1000L
    private const val PREFS = "zeflow_notification_rebind"
    private const val KEY_LAST_COMPONENT_REFRESH = "last_component_refresh"

    fun ensure(context: Context) {
        request(context)
        schedule(context)
    }

    fun request(context: Context) {
        val component = ComponentName(context, ZeFlowNotificationListenerService::class.java)
        if (!ZeFlowNotificationListenerService.isConnected()) {
            refreshComponentIfNeeded(context, component)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            NotificationListenerService.requestRebind(component)
        }
    }

    fun schedule(context: Context) {
        val alarmManager = context.getSystemService(AlarmManager::class.java) ?: return
        val pendingIntent = PendingIntent.getBroadcast(
            context,
            REQUEST_CODE,
            Intent(context, ZeFlowNotificationRebindReceiver::class.java)
                .setAction(ACTION_REBIND),
            PendingIntent.FLAG_UPDATE_CURRENT or immutableFlag(),
        )
        val triggerAt = SystemClock.elapsedRealtime() + INTERVAL_MILLIS
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            alarmManager.setAndAllowWhileIdle(
                AlarmManager.ELAPSED_REALTIME_WAKEUP,
                triggerAt,
                pendingIntent,
            )
        } else {
            alarmManager.set(
                AlarmManager.ELAPSED_REALTIME_WAKEUP,
                triggerAt,
                pendingIntent,
            )
        }
    }

    private fun refreshComponentIfNeeded(context: Context, component: ComponentName) {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        val now = System.currentTimeMillis()
        val lastRefresh = prefs.getLong(KEY_LAST_COMPONENT_REFRESH, 0L)
        if (now - lastRefresh < MIN_COMPONENT_REFRESH_MILLIS) {
            return
        }

        val packageManager = context.packageManager
        packageManager.setComponentEnabledSetting(
            component,
            PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
            PackageManager.DONT_KILL_APP,
        )
        packageManager.setComponentEnabledSetting(
            component,
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED,
            PackageManager.DONT_KILL_APP,
        )
        prefs.edit().putLong(KEY_LAST_COMPONENT_REFRESH, now).apply()
    }

    private fun immutableFlag(): Int {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PendingIntent.FLAG_IMMUTABLE
        } else {
            0
        }
    }
}
