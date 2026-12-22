package com.simform.flutter_credit_card.gyroscope

import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.view.Display
import android.view.Surface
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.EventChannel.EventSink

internal class GyroscopeStreamHandler(
    private val getDisplay: () -> Display?,
    private val sensorManager: SensorManager,
) : EventChannel.StreamHandler {
    private var display: Display? = null
    private var sensorEventListener: SensorEventListener? = null

    private val sensor: Sensor? by lazy {
        sensorManager.getDefaultSensor(Sensor.TYPE_GYROSCOPE)
    }

    override fun onListen(arguments: Any?, events: EventSink) {
        if (sensor == null) {
            events.error("SENSOR_UNAVAILABLE", "Gyroscope sensor is not available on this device.", null)
            return
        }
        // Read on each listen, as the activity may have changed since the last one.
        display = getDisplay()
        sensorEventListener = createSensorEventListener(events)
        // Gyroscope Event sample period set at 60 fps, specified in microseconds.
        sensorManager.registerListener(sensorEventListener, sensor, 16666)
    }

    override fun onCancel(arguments: Any?) {
        if (sensorEventListener != null) {
            sensorManager.unregisterListener(sensorEventListener)
            sensorEventListener = null
        }
    }

    private fun createSensorEventListener(events: EventSink): SensorEventListener {
        return object : SensorEventListener {
            override fun onAccuracyChanged(sensor: Sensor, accuracy: Int) {}

            override fun onSensorChanged(event: SensorEvent) =
                events.success(processForOrientation(event.values))
        }
    }

    private fun processForOrientation(values: FloatArray): DoubleArray {
        val display = display
        if (display == null) {
            return values.map { it.toDouble() }.toDoubleArray()
        } else {
            val arr = DoubleArray(3)

            val x = values[0].toDouble()
            val y = values[1].toDouble()
            val z = values[2].toDouble()

            when (display.rotation) {
                Surface.ROTATION_0 -> {
                    arr[0] = x
                    arr[1] = y
                    arr[2] = z
                }

                Surface.ROTATION_180 -> {
                    arr[0] = -x
                    arr[1] = -y
                    arr[2] = z
                }

                Surface.ROTATION_270 -> {
                    arr[0] = y
                    arr[1] = -x
                    arr[2] = z
                }

                Surface.ROTATION_90 -> {
                    arr[0] = -y
                    arr[1] = x
                    arr[2] = z
                }
            }

            return arr
        }
    }
}
