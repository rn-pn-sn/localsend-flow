package org.localsend.localsend_flow

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build

private const val alertChannelId = "flow_background_receive"
private const val alertNotificationId = 2101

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
                .build(),
        )
    } catch (_: SecurityException) {
        // POST_NOTIFICATIONS was denied. The request still waits on the receive screen.
    }
}
