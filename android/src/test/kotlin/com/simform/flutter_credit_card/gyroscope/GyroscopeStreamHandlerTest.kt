package com.simform.flutter_credit_card.gyroscope

import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.view.Display
import android.view.Surface
import io.flutter.plugin.common.EventChannel.EventSink
import org.junit.Assert.assertArrayEquals
import org.junit.Test
import org.mockito.ArgumentCaptor
import org.mockito.ArgumentMatchers.any
import org.mockito.ArgumentMatchers.anyInt
import org.mockito.Mockito.mock
import org.mockito.Mockito.verify
import org.mockito.Mockito.`when`

/** Checks that the device's axes are turned to match the axes of the screen. */
internal class GyroscopeStreamHandlerTest {
    @Test
    fun `keeps the axes in portrait`() =
        assertArrayEquals(doubleArrayOf(1.0, 2.0, 3.0), eventFor(Surface.ROTATION_0), 0.0)

    @Test
    fun `turns the axes at 90 degrees`() =
        assertArrayEquals(doubleArrayOf(-2.0, 1.0, 3.0), eventFor(Surface.ROTATION_90), 0.0)

    @Test
    fun `turns the axes upside down`() =
        assertArrayEquals(doubleArrayOf(-1.0, -2.0, 3.0), eventFor(Surface.ROTATION_180), 0.0)

    @Test
    fun `turns the axes at 270 degrees`() =
        assertArrayEquals(doubleArrayOf(2.0, -1.0, 3.0), eventFor(Surface.ROTATION_270), 0.0)

    /** The event sent to Flutter when the device reports a rotation of (1, 2, 3). */
    private fun eventFor(rotation: Int): DoubleArray {
        val display = mock(Display::class.java)
        `when`(display.rotation).thenReturn(rotation)
        val sensorManager = mock(SensorManager::class.java)
        `when`(sensorManager.getDefaultSensor(Sensor.TYPE_GYROSCOPE))
            .thenReturn(mock(Sensor::class.java))
        val sink = mock(EventSink::class.java)

        GyroscopeStreamHandler({ display }, sensorManager).onListen(null, sink)

        val listener = ArgumentCaptor.forClass(SensorEventListener::class.java)
        verify(sensorManager).registerListener(listener.capture(), any(Sensor::class.java), anyInt())
        listener.value.onSensorChanged(sensorEvent(1f, 2f, 3f))

        val event = ArgumentCaptor.forClass(Any::class.java)
        verify(sink).success(event.capture())
        return event.value as DoubleArray
    }

    /** SensorEvent has no public constructor and its values are final. */
    private fun sensorEvent(vararg values: Float): SensorEvent =
        mock(SensorEvent::class.java).also {
            SensorEvent::class.java.getField("values").apply { isAccessible = true }.set(it, values)
        }
}
