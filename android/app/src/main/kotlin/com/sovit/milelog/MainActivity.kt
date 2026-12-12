package com.sovit.milelog

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * The two Android runtime permissions that have no plugin we can rely on:
 * ACTIVITY_RECOGNITION (API 29+) and POST_NOTIFICATIONS (API 33+).
 *
 * Kept here instead of pulling in permission_handler, whose current Android
 * package builds against AGP 9 / Kotlin 2.3 and does not compile with this
 * project's toolchain.
 */
class MainActivity : FlutterActivity() {
    private val channelName = "milelog/permissions"
    private var pendingResult: MethodChannel.Result? = null
    private var pendingPermissions: Array<String> = emptyArray()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "status" -> result.success(
                        mapOf(
                            "activityRecognition" to hasActivityRecognition(),
                            "notifications" to areNotificationsEnabled(),
                        )
                    )

                    "request" -> request(call.argument<String>("kind"), result)

                    "openSettings" -> {
                        startActivity(
                            Intent(
                                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                                Uri.parse("package:$packageName"),
                            )
                        )
                        result.success(true)
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun hasActivityRecognition(): Boolean {
        // Below API 29 the permission does not exist; motion is always allowed.
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return true
        return ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.ACTIVITY_RECOGNITION,
        ) == PackageManager.PERMISSION_GRANTED
    }

    private fun areNotificationsEnabled(): Boolean =
        NotificationManagerCompat.from(this).areNotificationsEnabled()

    private fun request(kind: String?, result: MethodChannel.Result) {
        val permissions = when (kind) {
            "activityRecognition" -> {
                if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return result.success(true)
                arrayOf(Manifest.permission.ACTIVITY_RECOGNITION)
            }
            "notifications" -> {
                if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) {
                    return result.success(areNotificationsEnabled())
                }
                arrayOf(Manifest.permission.POST_NOTIFICATIONS)
            }
            else -> return result.success(false)
        }

        if (pendingResult != null) {
            // A second request while one is in flight would lose the first answer.
            return result.success(false)
        }
        pendingResult = result
        pendingPermissions = permissions
        requestPermissions(permissions, REQUEST_CODE)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != REQUEST_CODE) return
        val granted = grantResults.isNotEmpty() &&
            grantResults.all { it == PackageManager.PERMISSION_GRANTED }
        pendingResult?.success(granted)
        pendingResult = null
        pendingPermissions = emptyArray()
    }

    companion object {
        private const val REQUEST_CODE = 4401
    }
}
