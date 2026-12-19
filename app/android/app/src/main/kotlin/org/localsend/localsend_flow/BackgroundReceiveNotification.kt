package org.localsend.localsend_flow

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodChannel

private const val alertChannelId = "flow_background_receive"
private const val alertNotificationId = 2101
private const val listenChannelIdLegacy = "flow_background_active"
private const val clipboardChannelId = "flow_clipboard_notice_v2"
private const val clipboardChannelIdLegacy = "flow_clipboard_notice"
private const val clipboardNotificationId = 2102
private const val clipboardTimeoutMs = 4_000L

private val clipboardHandler = Handler(Looper.getMainLooper())
private var clipboardDismiss: Runnable? = null

/// A notice that vibrates, replaces itself, and disappears after a few seconds. Tapping it does not open the app.
fun showClipboardNotice(context: Context, channelName: String, text: String) {
    val manager = context.getSystemService(NotificationManager::class.java) ?: return
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
        manager.deleteNotificationChannel(clipboardChannelIdLegacy)
        if (manager.getNotificationChannel(clipboardChannelId) == null) {
            val channel = NotificationChannel(clipboardChannelId, channelName, NotificationManager.IMPORTANCE_HIGH)
            channel.setSound(null, null)
            channel.enableVibration(true)
            channel.setShowBadge(false)
            manager.createNotificationChannel(channel)
        }
    }
    val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
        Notification.Builder(context, clipboardChannelId)
    } else {
        @Suppress("DEPRECATION")
        Notification.Builder(context)
            .setPriority(Notification.PRIORITY_HIGH)
            .setSound(null)
            .setDefaults(Notification.DEFAULT_VIBRATE)
    }
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
        builder.setTimeoutAfter(clipboardTimeoutMs)
    }
    try {
        manager.notify(
            clipboardNotificationId,
            builder
                .setSmallIcon(R.mipmap.ic_launcher_monochrome)
                .setContentTitle(text)
                .setStyle(Notification.BigTextStyle().bigText(text))
                .setAutoCancel(true)
                .setOnlyAlertOnce(false)
                .build(),
        )
    } catch (_: SecurityException) {
        return
    }
    clipboardDismiss?.let { clipboardHandler.removeCallbacks(it) }
    val dismiss = Runnable { manager.cancel(clipboardNotificationId) }
    clipboardDismiss = dismiss
    clipboardHandler.postDelayed(dismiss, clipboardTimeoutMs)
}

/// The first listening channel played a sound. Android keeps that setting, so the channel is removed
/// and the service posts on a later id that stays silent.
fun dropNoisyBackgroundListenChannel(context: Context) {
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
        context.getSystemService(NotificationManager::class.java)?.deleteNotificationChannel(listenChannelIdLegacy)
    }
}

/// A high-importance notification. Tapping it brings the existing activity forward.
fun showBackgroundReceiveAlert(context: Context, channelName: String, title: String, body: String) {
    val manager = context.getSystemService(NotificationManager::class.java) ?: return
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && manager.getNotificationChannel(alertChannelId) == null) {
        val channel = NotificationChannel(alertChannelId, channelName, NotificationManager.IMPORTANCE_HIGH)
        channel.setShowBadge(false)
        manager.createNotificationChannel(channel)
    }
    val open = Intent(context, MainActivity::class.java).apply {
        flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_REORDER_TO_FRONT
    }
    val pending = PendingIntent.getActivity(
        context,
        0,
        open,
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )
    val dismiss = PendingIntent.getBroadcast(
        context,
        1,
        Intent(context, BackgroundReceiveAlertReceiver::class.java),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )
    val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
        Notification.Builder(context, alertChannelId)
    } else {
        @Suppress("DEPRECATION")
        Notification.Builder(context).setPriority(Notification.PRIORITY_HIGH)
    }
    try {
        manager.notify(
            alertNotificationId,
            builder
                .setSmallIcon(R.mipmap.ic_launcher_monochrome)
                .setContentTitle(title)
                .setContentText(body)
                .setAutoCancel(true)
                .setContentIntent(pending)
                .setDeleteIntent(dismiss)
                .build(),
        )
    } catch (_: SecurityException) {
        // POST_NOTIFICATIONS was denied. The request still waits on the receive screen.
    }
}

fun cancelBackgroundReceiveAlert(context: Context) {
    context.getSystemService(NotificationManager::class.java)?.cancel(alertNotificationId)
}

/// Tells Dart that the request heads-up was swiped away or cancelled, so the listening notice can return.
object BackgroundReceiveBridge {
    private var channel: MethodChannel? = null

    fun bind(channel: MethodChannel) {
        this.channel = channel
    }

    fun unbind(channel: MethodChannel) {
        if (this.channel === channel) {
            this.channel = null
        }
    }

    fun onAlertDismissed() {
        try {
            channel?.invokeMethod("backgroundReceiveAlertDismissed", null)
        } catch (_: Exception) {
            // The engine is already gone. Nothing is left to bring the notice back.
        }
    }
}

class BackgroundReceiveAlertReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        BackgroundReceiveBridge.onAlertDismissed()
    }
}
