package com.example.zeflow

import android.app.Activity
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val notificationChannelName = "zeflow/notifications"
    private var notificationChannel: MethodChannel? = null
    private var pendingImagePickResult: MethodChannel.Result? = null

    private val transactionReceiver =
        object : BroadcastReceiver() {
            override fun onReceive(context: Context?, intent: Intent?) {
                val transaction = intent?.getStringExtra(ZeFlowNotificationStore.EXTRA_TRANSACTION)
                    ?: return
                notificationChannel?.invokeMethod(
                    "onBankTransaction",
                    ZeFlowNotificationStore.decodeTransaction(transaction),
                )
            }
        }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        markQuickExpenseIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        markQuickExpenseIntent(intent)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        notificationChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            notificationChannelName,
        )
        notificationChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "isNotificationListenerEnabled" -> {
                    ZeFlowNotificationRebind.ensure(this)
                    result.success(isNotificationListenerEnabled())
                }
                "openNotificationAccessSettings" -> {
                    startActivity(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
                    ZeFlowNotificationRebind.ensure(this)
                    result.success(null)
                }
                "getPendingBankTransactions" -> {
                    ZeFlowNotificationRebind.ensure(this)
                    ZeFlowNotificationListenerService.scanCurrentNotifications()
                    result.success(ZeFlowNotificationStore.consumePending(this))
                }
                "consumeQuickExpenseRequest" -> {
                    result.success(consumeQuickExpenseRequest())
                }
                "updateHomeWidget" -> {
                    ZeFlowBudgetWidgetProvider.updateAll(this)
                    result.success(null)
                }
                "loadZeflowData" -> {
                    val key = call.arguments as? String ?: KEY_ZEFLOW_DATA
                    result.success(loadZeflowData(key))
                }
                "saveZeflowData" -> {
                    val arguments = call.arguments as? Map<*, *>
                    val key = arguments?.get("key") as? String ?: KEY_ZEFLOW_DATA
                    val value = arguments?.get("value") as? String
                    if (value == null) {
                        result.error("save_data_failed", "Missing value.", null)
                    } else {
                        getSharedPreferences(NATIVE_PREFS, Context.MODE_PRIVATE)
                            .edit()
                            .putString(key, value)
                            .apply()
                        result.success(null)
                    }
                }
                "pickProfileImage" -> {
                    pickProfileImage(result)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onStart() {
        super.onStart()
        ZeFlowNotificationRebind.ensure(this)
        val filter = IntentFilter(ZeFlowNotificationStore.ACTION_TRANSACTION_CAPTURED)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(transactionReceiver, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("DEPRECATION")
            registerReceiver(transactionReceiver, filter)
        }
    }

    override fun onStop() {
        unregisterReceiver(transactionReceiver)
        super.onStop()
    }

    @Deprecated("Deprecated by Android, but still the simplest API across old devices.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == REQUEST_PICK_PROFILE_IMAGE) {
            val result = pendingImagePickResult
            pendingImagePickResult = null

            if (result == null) {
                return
            }
            if (resultCode != Activity.RESULT_OK) {
                result.success(null)
                return
            }

            val uri = data?.data
            if (uri == null) {
                result.success(null)
                return
            }

            try {
                contentResolver.openInputStream(uri).use { stream ->
                    result.success(stream?.readBytes())
                }
            } catch (error: Exception) {
                result.error("image_read_failed", error.message, null)
            }
            return
        }

        super.onActivityResult(requestCode, resultCode, data)
    }

    private fun isNotificationListenerEnabled(): Boolean {
        val enabledListeners = Settings.Secure.getString(
            contentResolver,
            "enabled_notification_listeners",
        ) ?: return false
        return enabledListeners.lowercase().contains(packageName.lowercase())
    }

    private fun markQuickExpenseIntent(intent: Intent?) {
        if (intent?.action == ACTION_OPEN_QUICK_EXPENSE) {
            getSharedPreferences(NATIVE_PREFS, Context.MODE_PRIVATE)
                .edit()
                .putBoolean(KEY_OPEN_QUICK_EXPENSE, true)
                .apply()
        }
    }

    private fun consumeQuickExpenseRequest(): Boolean {
        val prefs = getSharedPreferences(NATIVE_PREFS, Context.MODE_PRIVATE)
        val shouldOpen = prefs.getBoolean(KEY_OPEN_QUICK_EXPENSE, false)
        if (shouldOpen) {
            prefs.edit().putBoolean(KEY_OPEN_QUICK_EXPENSE, false).apply()
        }
        return shouldOpen
    }

    private fun loadZeflowData(key: String): String? {
        val prefs = getSharedPreferences(NATIVE_PREFS, Context.MODE_PRIVATE)
        val current = prefs.getString(key, null)
        if (current != null) {
            return current
        }

        val legacy = getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            .getString("flutter.$key", null)
        if (legacy != null) {
            prefs.edit().putString(key, legacy).apply()
        }
        return legacy
    }

    private fun pickProfileImage(result: MethodChannel.Result) {
        if (pendingImagePickResult != null) {
            result.error("image_pick_busy", "Image picker is already open.", null)
            return
        }

        pendingImagePickResult = result
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "image/*"
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }

        try {
            @Suppress("DEPRECATION")
            startActivityForResult(intent, REQUEST_PICK_PROFILE_IMAGE)
        } catch (error: Exception) {
            pendingImagePickResult = null
            result.error("image_pick_unavailable", error.message, null)
        }
    }

    companion object {
        const val ACTION_OPEN_QUICK_EXPENSE = "com.example.zeflow.OPEN_QUICK_EXPENSE"
        private const val REQUEST_PICK_PROFILE_IMAGE = 6101
        private const val NATIVE_PREFS = "zeflow_native_bridge"
        private const val KEY_OPEN_QUICK_EXPENSE = "open_quick_expense"
        private const val KEY_ZEFLOW_DATA = "zeflow_data_v1"
    }
}
