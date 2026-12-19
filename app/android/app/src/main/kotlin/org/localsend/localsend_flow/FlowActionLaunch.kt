package org.localsend.localsend_flow

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.ActivityNotFoundException
import android.content.ClipData
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.webkit.MimeTypeMap
import androidx.core.content.FileProvider
import java.io.File
import java.util.Locale

private const val deferredChannelId = "flow_flow_action"
private const val deferredNotificationId = 2103

/// [FLOW] Starts a flow action. Android drops a background startActivity without an error,
/// so a launch that the OS would block is posted as a notification instead.
object FlowActionLaunch {
    @Volatile
    var activityResumed: Boolean = false

    fun launch(
        context: Context,
        packageName: String?,
        files: List<String>?,
        deferredChannel: String,
        deferredTitle: String,
        deferredBody: String,
    ): Boolean {
        if (packageName.isNullOrBlank()) return false
        val app = context.applicationContext
        val received = files?.filter { it.isNotEmpty() }.orEmpty()
        val intent = try {
            buildIntent(app, packageName, received) ?: return false
        } catch (_: ActivityNotFoundException) {
            return false
        } catch (_: IllegalArgumentException) {
            return false
        }
        if (canStartNow(app)) {
            try {
                app.startActivity(intent)
                return true
            } catch (_: ActivityNotFoundException) {
                return false
            } catch (_: IllegalArgumentException) {
                return false
            } catch (_: Exception) {
                // Fall through: a blocked or destroyed host still gets the tap notification.
            }
        }
        return showDeferred(app, intent, deferredChannel, deferredTitle, deferredBody)
    }

    private fun canStartNow(context: Context): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) {
            return true
        }
        if (activityResumed) {
            return true
        }
        return Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && Settings.canDrawOverlays(context)
    }

    private fun buildIntent(context: Context, packageName: String, files: List<String>): Intent? {
        if (files.isEmpty()) {
            val intent = context.packageManager.getLaunchIntentForPackage(packageName) ?: return null
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            return intent
        }
        return if (files.size == 1) {
            viewIntent(context, packageName, files[0])
        } else {
            sendMultipleIntent(context, packageName, files)
        }
    }

    private fun shareUri(context: Context, path: String): Uri {
        if (path.startsWith("content://")) return Uri.parse(path)
        return FileProvider.getUriForFile(context, "${context.packageName}.flow_action", File(path))
    }

    private fun shareMime(context: Context, path: String, uri: Uri): String {
        val extension = MimeTypeMap.getFileExtensionFromUrl(path)
        val mapped = if (extension.isNotEmpty()) {
            MimeTypeMap.getSingleton().getMimeTypeFromExtension(extension.lowercase(Locale.ROOT))
        } else {
            null
        }
        return mapped ?: context.contentResolver.getType(uri) ?: "*/*"
    }

    private fun grantRead(context: Context, packageName: String, uri: Uri) {
        context.grantUriPermission(packageName, uri, Intent.FLAG_GRANT_READ_URI_PERMISSION)
    }

    private fun viewIntent(context: Context, packageName: String, path: String): Intent {
        val uri = shareUri(context, path)
        grantRead(context, packageName, uri)
        return Intent(Intent.ACTION_VIEW).apply {
            setPackage(packageName)
            setDataAndType(uri, shareMime(context, path, uri))
            clipData = ClipData.newRawUri("", uri)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
        }
    }

    private fun sendMultipleIntent(context: Context, packageName: String, paths: List<String>): Intent {
        val uris = ArrayList<Uri>(paths.size)
        for (path in paths) {
            val uri = shareUri(context, path)
            grantRead(context, packageName, uri)
            uris.add(uri)
        }
        val clip = ClipData.newRawUri("", uris[0])
        for (uri in uris.drop(1)) {
            clip.addItem(ClipData.Item(uri))
        }
        return Intent(Intent.ACTION_SEND_MULTIPLE).apply {
            setPackage(packageName)
            type = "*/*"
            putParcelableArrayListExtra(Intent.EXTRA_STREAM, uris)
            clipData = clip
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK)
        }
    }

    private fun showDeferred(
        context: Context,
        intent: Intent,
        channelName: String,
        title: String,
        body: String,
    ): Boolean {
        val manager = context.getSystemService(NotificationManager::class.java) ?: return false
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && manager.getNotificationChannel(deferredChannelId) == null) {
            val channel = NotificationChannel(
                deferredChannelId,
                channelName.ifBlank { title },
                NotificationManager.IMPORTANCE_HIGH,
            )
            channel.setShowBadge(false)
            manager.createNotificationChannel(channel)
        }
        val pending = PendingIntent.getActivity(
            context,
            deferredNotificationId,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(context, deferredChannelId)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(context).setPriority(Notification.PRIORITY_HIGH)
        }
        return try {
            manager.notify(
                deferredNotificationId,
                builder
                    .setSmallIcon(R.mipmap.ic_launcher_monochrome)
                    .setContentTitle(title.ifBlank { body })
                    .setContentText(body)
                    .setAutoCancel(true)
                    .setContentIntent(pending)
                    .build(),
            )
            true
        } catch (_: SecurityException) {
            false
        }
    }
}
