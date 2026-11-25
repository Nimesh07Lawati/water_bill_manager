package com.example.water_bill_manager

import android.os.Build
import com.google.android.gms.common.ConnectionResult
import com.google.android.gms.common.GoogleApiAvailability
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "deviceInfo" -> result.success(deviceInfo())
                    else -> result.notImplemented()
                }
            }
    }

    /**
     * Everything StartupReport needs to explain a failure that only happens
     * on someone else's phone. Play Services is the headline: push
     * notifications are the one feature with a hard dependency on it, and a
     * device missing it is invisible from the Dart side otherwise.
     */
    private fun deviceInfo(): Map<String, String> {
        val availability = GoogleApiAvailability.getInstance()
        val code = availability.isGooglePlayServicesAvailable(this)

        return mapOf(
            "manufacturer" to Build.MANUFACTURER,
            "model" to Build.MODEL,
            "android" to "${Build.VERSION.RELEASE} (API ${Build.VERSION.SDK_INT})",
            "playServices" to describePlayServices(code),
            "playServicesCode" to code.toString(),
        )
    }

    private fun describePlayServices(code: Int): String = when (code) {
        ConnectionResult.SUCCESS -> "available"
        ConnectionResult.SERVICE_MISSING -> "MISSING — not installed"
        ConnectionResult.SERVICE_UPDATING -> "updating"
        ConnectionResult.SERVICE_VERSION_UPDATE_REQUIRED -> "OUT OF DATE"
        ConnectionResult.SERVICE_DISABLED -> "DISABLED"
        ConnectionResult.SERVICE_INVALID -> "INVALID"
        else -> "unavailable (code $code)"
    }

    private companion object {
        const val CHANNEL = "water_bill_manager/diagnostics"
    }
}
