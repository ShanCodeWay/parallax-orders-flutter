package lk.shancodeway.parallax_orders

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createNotificationChannel()
    }

    /** High-importance channel used by the Cloud Functions, so pushes pop up on screen. */
    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel(
            "parallax_high_importance",
            "Order updates",
            NotificationManager.IMPORTANCE_HIGH
        ).apply {
            description = "Order status changes, new remarks and exported files"
        }
        getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
    }
}