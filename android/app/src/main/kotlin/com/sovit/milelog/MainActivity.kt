package com.sovit.milelog

import android.Manifest
import android.app.PendingIntent
import android.bluetooth.BluetoothA2dp
import android.bluetooth.BluetoothProfile
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.location.Geocoder
import android.media.AudioDeviceInfo
import android.media.AudioManager
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import com.google.android.gms.location.ActivityRecognition
import com.google.android.gms.location.ActivityRecognitionResult
import com.google.android.gms.location.DetectedActivity
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.util.Locale
import java.util.concurrent.Executors

/**
 * The Android-only signals the recorder needs, none of which have a plugin that
 * compiles against this project's toolchain (AGP 8.11 / Kotlin 2.2.20):
 *
 *  - milelog/permissions     (method) ACTIVITY_RECOGNITION, POST_NOTIFICATIONS
 *  - milelog/activity        (events) "in_vehicle" / "not_in_vehicle"
 *  - milelog/car_bluetooth   (events) "connected" / "disconnected"
 *
 * Activity Recognition is the cheap idle trigger; the A2DP connection is the
 * strongest "about to drive" signal and costs nothing because the OS already
 * broadcasts it.
 */
class MainActivity : FlutterActivity() {
    private var pendingResult: MethodChannel.Result? = null

    private var activitySink: EventChannel.EventSink? = null
    private var activityUpdatesRequested = false
    private var activityReceiverRegistered = false

    private var bluetoothSink: EventChannel.EventSink? = null
    private var bluetoothReceiverRegistered = false

    /// Geocoder lookups never block the platform thread; one worker keeps the
    /// OS geocoder from being called concurrently.
    private val geocoderExecutor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    private val activityReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            if (!ActivityRecognitionResult.hasResult(intent)) return
            val result = ActivityRecognitionResult.extractResult(intent) ?: return
            val activity = result.mostProbableActivity
            val inVehicle = activity.type == DetectedActivity.IN_VEHICLE &&
                activity.confidence >= IN_VEHICLE_MIN_CONFIDENCE
            activitySink?.success(if (inVehicle) "in_vehicle" else "not_in_vehicle")
        }
    }

    private val bluetoothReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            if (intent.action != BluetoothA2dp.ACTION_CONNECTION_STATE_CHANGED) return
            when (intent.getIntExtra(BluetoothProfile.EXTRA_STATE, -1)) {
                BluetoothProfile.STATE_CONNECTED -> bluetoothSink?.success("connected")
                BluetoothProfile.STATE_DISCONNECTED -> bluetoothSink?.success("disconnected")
                else -> Unit // CONNECTING / DISCONNECTING carry no decision
            }
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        MethodChannel(messenger, "milelog/permissions").setMethodCallHandler { call, result ->
            when (call.method) {
                "status" -> result.success(
                    mapOf(
                        "activityRecognition" to hasActivityRecognition(),
                        "notifications" to areNotificationsEnabled(),
                    )
                )
                "request" -> requestPermission(call.argument<String>("kind"), result)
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

        EventChannel(messenger, "milelog/activity").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    activitySink = events
                    startActivityUpdates(events)
                }

                override fun onCancel(arguments: Any?) {
                    activitySink = null
                    stopActivityUpdates()
                }
            },
        )

        EventChannel(messenger, "milelog/car_bluetooth").setStreamHandler(
            object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    bluetoothSink = events
                    startBluetoothWatch(events)
                }

                override fun onCancel(arguments: Any?) {
                    bluetoothSink = null
                    stopBluetoothWatch()
                }
            },
        )

        // Reverse geocoding through the OS. Two lookups per trip, no map SDK and
        // no per-request billing.
        val geocoder = Geocoder(this, Locale.getDefault())
        MethodChannel(messenger, "milelog/geocode").setMethodCallHandler { call, result ->
            if (call.method != "reverse") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val lat = call.argument<Double>("lat")
            val lng = call.argument<Double>("lng")
            if (lat == null || lng == null || !Geocoder.isPresent()) {
                result.success(null)
                return@setMethodCallHandler
            }
            geocoderExecutor.execute {
                val address = try {
                    @Suppress("DEPRECATION")
                    geocoder.getFromLocation(lat, lng, 1)
                        ?.firstOrNull()
                        ?.getAddressLine(0)
                } catch (error: Exception) {
                    null
                }
                mainHandler.post { result.success(address) }
            }
        }
    }

    // ------------------------------------------------------------------ activity

    private fun activityPendingIntent(): PendingIntent {
        val intent = Intent(ACTION_ACTIVITY).setPackage(packageName)
        val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }
        return PendingIntent.getBroadcast(this, 0, intent, flags)
    }

    private fun startActivityUpdates(events: EventChannel.EventSink?) {
        if (!hasActivityRecognition()) {
            events?.error("denied", "ACTIVITY_RECOGNITION is not granted", null)
            return
        }
        if (activityUpdatesRequested) return
        try {
            ContextCompat.registerReceiver(
                this,
                activityReceiver,
                IntentFilter(ACTION_ACTIVITY),
                ContextCompat.RECEIVER_NOT_EXPORTED,
            )
            activityReceiverRegistered = true
            ActivityRecognition.getClient(this)
                .requestActivityUpdates(ACTIVITY_INTERVAL_MS, activityPendingIntent())
            activityUpdatesRequested = true
        } catch (error: Exception) {
            events?.error("unavailable", error.message, null)
            stopActivityUpdates()
        }
    }

    private fun stopActivityUpdates() {
        if (!activityUpdatesRequested && !activityReceiverRegistered) return
        try {
            ActivityRecognition.getClient(this).removeActivityUpdates(activityPendingIntent())
        } catch (ignored: Exception) {
        }
        if (activityReceiverRegistered) {
            try {
                unregisterReceiver(activityReceiver)
            } catch (ignored: IllegalArgumentException) {
            }
            activityReceiverRegistered = false
        }
        activityUpdatesRequested = false
    }

    // ----------------------------------------------------------------- bluetooth

    private fun startBluetoothWatch(events: EventChannel.EventSink?) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
            ContextCompat.checkSelfPermission(this, Manifest.permission.BLUETOOTH_CONNECT) !=
            PackageManager.PERMISSION_GRANTED
        ) {
            events?.error("denied", "BLUETOOTH_CONNECT is not granted", null)
            return
        }
        if (bluetoothReceiverRegistered) return
        try {
            ContextCompat.registerReceiver(
                this,
                bluetoothReceiver,
                IntentFilter(BluetoothA2dp.ACTION_CONNECTION_STATE_CHANGED),
                ContextCompat.RECEIVER_NOT_EXPORTED,
            )
            bluetoothReceiverRegistered = true
            // Report the current state right away: the car may already be
            // connected when the app starts.
            events?.success(if (isCarAudioConnected()) "connected" else "disconnected")
        } catch (error: Exception) {
            events?.error("unavailable", error.message, null)
        }
    }

    private fun stopBluetoothWatch() {
        if (!bluetoothReceiverRegistered) return
        try {
            unregisterReceiver(bluetoothReceiver)
        } catch (ignored: IllegalArgumentException) {
        }
        bluetoothReceiverRegistered = false
    }

    private fun isCarAudioConnected(): Boolean {
        val manager = getSystemService(Context.AUDIO_SERVICE) as? AudioManager ?: return false
        return manager.getDevices(AudioManager.GET_DEVICES_OUTPUTS).any {
            it.type == AudioDeviceInfo.TYPE_BLUETOOTH_A2DP
        }
    }

    // --------------------------------------------------------------- permission

    private fun hasActivityRecognition(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return true
        return ContextCompat.checkSelfPermission(
            this,
            Manifest.permission.ACTIVITY_RECOGNITION,
        ) == PackageManager.PERMISSION_GRANTED
    }

    private fun areNotificationsEnabled(): Boolean =
        NotificationManagerCompat.from(this).areNotificationsEnabled()

    private fun requestPermission(kind: String?, result: MethodChannel.Result) {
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
    }

    override fun onDestroy() {
        stopActivityUpdates()
        stopBluetoothWatch()
        geocoderExecutor.shutdown()
        super.onDestroy()
    }

    companion object {
        private const val REQUEST_CODE = 4401
        private const val ACTION_ACTIVITY = "com.sovit.milelog.ACTIVITY_UPDATE"
        private const val ACTIVITY_INTERVAL_MS = 30_000L
        private const val IN_VEHICLE_MIN_CONFIDENCE = 60
    }
}
