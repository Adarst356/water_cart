package com.solution.water_kart

import android.location.Address
import android.location.Geocoder
import android.os.Build
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import java.util.Locale

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.solution.water_kart/geocoder"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "getNativeAddress") {
                val lat = call.argument<Double>("lat")
                val lng = call.argument<Double>("lng")

                if (lat != null && lng != null) {
                    CoroutineScope(Dispatchers.IO).launch {
                        try {
                            val geocoder = Geocoder(this@MainActivity, Locale.getDefault())

                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                                geocoder.getFromLocation(lat, lng, 1) { addresses ->
                                    sendAddressToFlutter(addresses, result)
                                }
                            } else {
                                @Suppress("DEPRECATION")
                                val addresses = geocoder.getFromLocation(lat, lng, 1)
                                sendAddressToFlutter(addresses, result)
                            }
                        } catch (e: Exception) {
                            withContext(Dispatchers.Main) {
                                result.error("GEO_ERROR", e.message, null)
                            }
                        }
                    }
                } else {
                    result.error("INVALID_ARGS", "Lat and Lng are required", null)
                }
            } else {
                result.notImplemented()
            }
        }
    }

    private fun sendAddressToFlutter(addresses: List<Address>?, result: MethodChannel.Result) {
        runOnUiThread {
            if (!addresses.isNullOrEmpty()) {
                val address = addresses[0]
                val addressLines = mutableListOf<String>()

                for (i in 0..address.maxAddressLineIndex) {
                    addressLines.add(address.getAddressLine(i))
                }

                val responseMap = mapOf(
                    "fullAddress" to addressLines.joinToString(", "),
                    "name" to (address.featureName ?: ""),
                    "street" to (address.thoroughfare ?: ""),
                    "locality" to (address.locality ?: ""),
                    "subLocality" to (address.subLocality ?: ""),
                    "administrativeArea" to (address.adminArea ?: ""),
                    "subAdministrativeArea" to (address.subAdminArea ?: ""),
                    "postalCode" to (address.postalCode ?: ""),
                    "country" to (address.countryName ?: "")
                )
                result.success(responseMap)
            } else {
                result.error("NOT_FOUND", "Address not found", null)
            }
        }
    }
}