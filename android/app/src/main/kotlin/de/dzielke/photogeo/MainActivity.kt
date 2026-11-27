package de.dzielke.photogeo

import android.hardware.GeomagneticField
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "photogeo/geomagnetic"
        ).setMethodCallHandler { call, result ->
            if (call.method == "getDeclination") {
                val latitude = call.argument<Double>("latitude")!!
                val longitude = call.argument<Double>("longitude")!!
                val altitude = call.argument<Double>("altitude")!!

                val field = GeomagneticField(
                    latitude.toFloat(),
                    longitude.toFloat(),
                    altitude.toFloat(),
                    System.currentTimeMillis()
                )

                result.success(field.declination.toDouble())
            } else {
                result.notImplemented()
            }
        }
    }
}
